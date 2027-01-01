using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class TechOrders : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Technician, Roles.Admin);
            if (!IsPostBack) Bind();
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        protected void btnFilter_Click(object sender, EventArgs e) { Bind(); }

        private void Bind()
        {
            var where = new List<string>();
            var parms = new List<SqlParameter>();

            string kw = txtSearch.Text.Trim();
            if (kw.Length > 0)
            {
                int invId = 0, vmId = 0;
                if (kw.StartsWith("DH-", StringComparison.OrdinalIgnoreCase))
                {
                    var parts = kw.Split('-');
                    if (parts.Length >= 3) int.TryParse(parts[2], out invId);
                }
                else if (kw.StartsWith("VM-", StringComparison.OrdinalIgnoreCase))
                {
                    var parts = kw.Split('-');
                    if (parts.Length >= 3) int.TryParse(parts[2], out vmId);
                }

                if (invId > 0)
                {
                    where.Add("i.InvoiceId=@invId");
                    parms.Add(DataAccess.Param("@invId", invId));
                }
                else if (vmId > 0)
                {
                    where.Add("i.VmId=@vmId");
                    parms.Add(DataAccess.Param("@vmId", vmId));
                }
                else
                {
                    where.Add("(u.Email LIKE '%' + @kw + '%' OR u.FullName LIKE '%' + @kw + '%' OR p.Name LIKE '%' + @kw + '%')");
                    parms.Add(DataAccess.Param("@kw", kw));
                }
            }

            string st = ddlVmStatus.SelectedValue;
            if (st == "Running" || st == "Stopped" || st == "Suspended" || st == "Cancelled")
            {
                where.Add("vm.Status=@st");
                parms.Add(DataAccess.Param("@st", st));
            }

            string sql =
                "SELECT TOP 200 i.InvoiceId, i.UserId, i.VmId, i.Amount, i.DiscountPercent, " +
                "i.Status AS InvoiceStatus, i.CreatedAt, u.Email AS CustomerEmail, " +
                "ISNULL(p.Name, N'—') AS PlanName, ISNULL(vm.Status, 'Cancelled') AS VmStatus, " +
                "ISNULL(vm.StartAt, i.CreatedAt) AS VmStartAt " +
                "FROM Invoices i " +
                "JOIN Users u ON u.UserId=i.UserId " +
                "LEFT JOIN VirtualMachines vm ON vm.VmId=i.VmId " +
                "LEFT JOIN Plans p ON p.PlanId=vm.PlanId" +
                (where.Count > 0 ? " WHERE " + string.Join(" AND ", where.ToArray()) : "") +
                " ORDER BY i.InvoiceId DESC";

            gvOrders.DataSource = DataAccess.Query(sql, parms.ToArray());
            gvOrders.DataBind();
        }

        protected void gvOrders_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "RefundVm") return;
            var parts = Convert.ToString(e.CommandArgument).Split('|');
            if (parts.Length < 3) return;
            int ownerId, vmId, invId;
            if (!int.TryParse(parts[0], out ownerId) || !int.TryParse(parts[1], out vmId) || !int.TryParse(parts[2], out invId))
            {
                ShowMsg("Thông tin đơn hàng không hợp lệ.", false);
                return;
            }

            // Lý do hoàn tiền bắt buộc 5–300 ký tự, ghi vào audit.
            string reason = (txtRefundReason.Text ?? "").Trim();
            if (reason.Length < 5 || reason.Length > 300)
            {
                ShowMsg("Vui lòng nhập lý do hoàn tiền từ 5 đến 300 ký tự trước khi xử lý.", false);
                Bind();
                return;
            }

            // Hóa đơn phải khớp đúng đơn/máy/khách; trần hoàn là tổng đã trả của máy.
            object matchObj = DataAccess.Scalar(
                "SELECT COUNT(*) FROM Invoices WHERE InvoiceId=@inv AND VmId=@vm AND UserId=@uid",
                DataAccess.Param("@inv", invId),
                DataAccess.Param("@vm", vmId),
                DataAccess.Param("@uid", ownerId));
            if (matchObj == null || Convert.ToInt32(matchObj) != 1)
            {
                ShowMsg("Hóa đơn không khớp đơn hàng/máy/khách hàng, không xử lý hoàn tiền.", false);
                Bind();
                return;
            }
            object paidObj = DataAccess.Scalar(
                "SELECT ISNULL(SUM(Amount),0) FROM Invoices WHERE VmId=@vm AND UserId=@uid AND Status='Paid'",
                DataAccess.Param("@vm", vmId),
                DataAccess.Param("@uid", ownerId));
            decimal paidTotal = paidObj == null || paidObj == DBNull.Value ? 0m : Convert.ToDecimal(paidObj);

            // Kỹ thuật viên chỉ tự hoàn tối đa 500.000 đ; trên ngưỡng cần Admin duyệt cấp hai.
            if (AuthHelper.CurrentRole != Roles.Admin && paidTotal > 500000m)
            {
                ShowMsg("Tổng đã trả của máy là " + paidTotal.ToString("N0") +
                    " đ, vượt ngưỡng 500.000 đ của kỹ thuật viên. Cần Admin duyệt và xử lý.", false);
                Bind();
                return;
            }

            // Sử dụng đúng transaction nguyên tử CancelMachine để hoàn tiền đúng phần chưa dùng và trả tài nguyên node.
            string err = ProvisioningService.CancelMachine(ownerId, vmId);
            if (err != null)
            {
                ShowMsg("Không xử lý được hoàn tiền: " + err, false);
            }
            else
            {
                AuditLog.Write("TechRefund",
                    "Actor=" + AuthHelper.CurrentUserId.Value + "; InvoiceId=" + invId + "; VmId=" + vmId +
                    "; Owner=" + ownerId + "; PaidTotal=" + paidTotal.ToString("N0") + "; Reason=" + reason);
                ShowMsg("Đã xử lý trả hàng & hoàn tiền phần chưa dùng cho đơn #" + invId + " (VM #" + vmId + ").", true);
            }
            Bind();
        }
    }
}
