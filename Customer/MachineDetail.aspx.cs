using System;
using System.Data;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class MachineDetail : Page
    {
        private int VmId
        {
            get
            {
                int id;
                return int.TryParse(Request.QueryString["id"], out id) ? id : 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Chỉ Customer, và truy vấn luôn kèm UserId nên không xem được máy người khác
            // dù sửa id trên URL (chống IDOR).
            AuthHelper.RequireRole(Roles.Customer);
            if (!IsPostBack) { RequestToken.Get(ViewState); /* seed token ở GET: bấm đúp dùng chung token */ Bind(); }
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        private void Bind()
        {
            var rows = DataAccess.Query(
                "SELECT vm.*, p.Name AS PlanName, p.Category, p.CpuCores, p.RamGb, p.SsdGb, " +
                "p.GpuCount, p.PricePerHour, p.PricePerMonth, n.Name AS NodeName, n.Location AS NodeLocation " +
                "FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                "JOIN Nodes n ON n.NodeId=vm.NodeId WHERE vm.VmId=@vm AND vm.UserId=@uid",
                DataAccess.Param("@vm", VmId),
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            if (rows.Rows.Count == 0)
            {
                pnlDetail.Visible = false;
                ShowMsg("Không tìm thấy máy của bạn. Kiểm tra lại đường link hoặc quay về danh sách máy.", false);
                return;
            }

            var r = rows.Rows[0];
            pnlDetail.Visible = true;
            lblVmId.Text = "#" + Convert.ToInt32(r["VmId"]);
            // HtmlEncode mọi chuỗi lấy từ DB trước khi đưa vào Label (chống XSS).
            lblPlanName.Text = HttpUtility.HtmlEncode(Convert.ToString(r["PlanName"]));
            lblCategory.Text = HttpUtility.HtmlEncode(Convert.ToString(r["Category"]));
            lblCpu.Text = Convert.ToInt32(r["CpuCores"]).ToString();
            lblRam.Text = Convert.ToInt32(r["RamGb"]).ToString();
            lblSsd.Text = Convert.ToInt32(r["SsdGb"]).ToString();
            lblGpu.Text = Convert.ToInt32(r["GpuCount"]).ToString();
            lblPriceMonth.Text = Convert.ToDecimal(r["PricePerMonth"]).ToString("N0");
            lblPriceHour.Text = Convert.ToDecimal(r["PricePerHour"]).ToString("N0");

            var status = Convert.ToString(r["Status"]);
            lblStatus.Text = "<span class=\"badge " + StatusClass(status) + "\">" +
                             HttpUtility.HtmlEncode(status) + "</span>";
            lblOs.Text = HttpUtility.HtmlEncode(Convert.ToString(r["OsName"]));
            lblIp.Text = HttpUtility.HtmlEncode(Convert.ToString(r["IpAddress"]));
            lblNode.Text = HttpUtility.HtmlEncode(Convert.ToString(r["NodeName"])) +
                           (r["NodeLocation"] == DBNull.Value ? "" :
                            " (" + HttpUtility.HtmlEncode(Convert.ToString(r["NodeLocation"])) + ")");
            lblStartAt.Text = Convert.ToDateTime(r["StartAt"]).ToString("dd/MM/yyyy HH:mm");
            var expireAt = Convert.ToDateTime(r["ExpireAt"]);
            lblExpireAt.Text = expireAt.ToString("dd/MM/yyyy HH:mm");
            var daysLeft = (expireAt - DateTime.Now).Days;
            lblDaysLeft.Text = status == "Cancelled" ? "đã hủy" :
                daysLeft >= 0 ? "còn " + daysLeft + " ngày" : "đã quá hạn " + (-daysLeft) + " ngày";

            var cancelled = status == "Cancelled";
            btnStart.Enabled = !cancelled && status != "Running";
            btnStop.Enabled = !cancelled && status == "Running";
            btnRenew.Enabled = !cancelled;
            ddlMonths.Enabled = !cancelled;
            btnCancel.Enabled = !cancelled;

            BindUsage();
            gvInvoices.DataSource = DataAccess.Query(
                "SELECT InvoiceId, Amount, DiscountPercent, Status, CreatedAt FROM Invoices " +
                "WHERE VmId=@vm AND UserId=@uid ORDER BY InvoiceId DESC",
                DataAccess.Param("@vm", VmId),
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gvInvoices.DataBind();
        }

        private void BindUsage()
        {
            var usage = DataAccess.Query(
                "SELECT TOP 1 CpuPercent, RamPercent, BandwidthMb, RecordedAt FROM UsageLogs " +
                "WHERE VmId=@vm ORDER BY RecordedAt DESC, UsageId DESC",
                DataAccess.Param("@vm", VmId));
            if (usage.Rows.Count == 0)
            {
                lblUsageCpu.Text = lblUsageRam.Text = lblBandwidth.Text = lblUsageAt.Text = "chưa có dữ liệu";
                return;
            }
            var u = usage.Rows[0];
            lblUsageCpu.Text = Convert.ToInt32(u["CpuPercent"]) + "%";
            lblUsageRam.Text = Convert.ToInt32(u["RamPercent"]) + "%";
            lblBandwidth.Text = Convert.ToInt64(u["BandwidthMb"]).ToString("N0") + " MB";
            lblUsageAt.Text = Convert.ToDateTime(u["RecordedAt"]).ToString("dd/MM/yyyy HH:mm");
        }

        private static string StatusClass(string status)
        {
            // Whitelist class CSS, không đưa thẳng chuỗi DB vào thuộc tính class.
            switch (status)
            {
                case "Running": return "running";
                case "Stopped": return "stopped";
                case "Suspended": return "suspended";
                case "Cancelled": return "cancelled";
                default: return "stopped";
            }
        }

        protected void btnStart_Click(object sender, EventArgs e)
        {
            var error = ProvisioningService.SetStatus(AuthHelper.CurrentUserId.Value, VmId, "Running");
            ShowMsg(error ?? "Đã bật máy.", error == null);
            Bind();
        }

        protected void btnStop_Click(object sender, EventArgs e)
        {
            var error = ProvisioningService.SetStatus(AuthHelper.CurrentUserId.Value, VmId, "Stopped");
            ShowMsg(error ?? "Đã tắt máy.", error == null);
            Bind();
        }

        protected void btnRenew_Click(object sender, EventArgs e)
        {
            int months;
            if (!int.TryParse(ddlMonths.SelectedValue, out months) ||
                (months != 1 && months != 3 && months != 6 && months != 12))
            { ShowMsg("Số tháng gia hạn không hợp lệ.", false); return; }
            var error = ProvisioningService.RenewMachine(AuthHelper.CurrentUserId.Value, VmId, months,
                RequestToken.Get(ViewState));
            if (error == null || RequestToken.IsDuplicateMessage(error))
                RequestToken.Rotate(ViewState);
            ShowMsg(error ?? "Đã gia hạn " + months + " tháng.", error == null);
            Bind();
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            var error = ProvisioningService.CancelMachine(AuthHelper.CurrentUserId.Value, VmId);
            ShowMsg(error ?? "Đã hủy máy và hoàn tiền phần chưa dùng vào ví.", error == null);
            Bind();
        }
    }
}
