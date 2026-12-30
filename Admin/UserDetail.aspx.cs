using System;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class AdminUserDetail : Page
    {
        private int TargetUserId
        {
            get
            {
                int id;
                return int.TryParse(Request.QueryString["id"], out id) ? id : 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack) Bind();
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        private void Bind()
        {
            var dt = DataAccess.Query(
                "SELECT u.*, r.Name AS RoleName, ISNULL(w.Balance, 0) AS Balance " +
                "FROM Users u JOIN Roles r ON r.RoleId=u.RoleId " +
                "LEFT JOIN Wallets w ON w.UserId=u.UserId " +
                "WHERE u.UserId=@id",
                DataAccess.Param("@id", TargetUserId));
            if (dt.Rows.Count == 0)
            {
                pnlDetail.Visible = false;
                btnToggle.Visible = false;
                lblCustomerCode.Text = "";
                ShowMsg("Không tìm thấy người dùng.", false);
                return;
            }

            var r = dt.Rows[0];
            pnlDetail.Visible = true;
            btnToggle.Visible = true;
            string code = EntityCode.CustomerCode(TargetUserId);
            lblCustomerCode.Text = "<code class=\"mono vm-code\" style=\"vertical-align:middle;margin-left:6px\">" +
                HttpUtility.HtmlEncode(code) + "</code>";

            lblFullName.Text = HttpUtility.HtmlEncode(Convert.ToString(r["FullName"]));
            lblEmail.Text = HttpUtility.HtmlEncode(Convert.ToString(r["Email"]));
            lblPhone.Text = r["Phone"] == DBNull.Value || string.IsNullOrWhiteSpace(Convert.ToString(r["Phone"]))
                ? "—" : HttpUtility.HtmlEncode(Convert.ToString(r["Phone"]));
            lblRole.Text = "<span class=\"badge\">" + HttpUtility.HtmlEncode(Convert.ToString(r["RoleName"])) + "</span>";

            bool online = false;
            string lastSeenText = "Chưa ghi nhận";
            if (r["LastSeenAt"] != DBNull.Value)
            {
                var ls = Convert.ToDateTime(r["LastSeenAt"]);
                online = (DateTime.Now - ls).TotalMinutes <= 5;
                lastSeenText = ls.ToString("dd/MM/yyyy HH:mm:ss");
            }
            lblPresence.Text = online
                ? "<span class=\"badge running\">● Online</span>"
                : "<span class=\"badge stopped\">● Offline</span>";
            lblLastSeen.Text = HttpUtility.HtmlEncode(lastSeenText);

            bool active = Convert.ToBoolean(r["IsActive"]);
            lblAccountStatus.Text = active
                ? "<span class=\"badge running\">Hoạt động</span>"
                : "<span class=\"badge cancelled\">Đã khóa</span>";
            btnToggle.Text = active ? "Khóa tài khoản" : "Mở khóa tài khoản";
            btnToggle.CssClass = active ? "btn danger btn-sm" : "btn btn-sm";

            lblCreatedAt.Text = Convert.ToDateTime(r["CreatedAt"]).ToString("dd/MM/yyyy HH:mm");
            lblBalance.Text = Convert.ToDecimal(r["Balance"]).ToString("N0") + " đ";
            lblFailedLogins.Text = Convert.ToInt32(r["FailedLoginCount"]).ToString();

            var summary = DataAccess.Query(
                "SELECT " +
                "ISNULL(SUM(CASE WHEN Type IN ('Topup','Deposit') AND Amount > 0 THEN Amount ELSE 0 END),0) AS Topup, " +
                "ISNULL(SUM(CASE WHEN Type IN ('Charge','Rent','Renew','DockerGpu') THEN ABS(Amount) ELSE 0 END),0) AS Spend, " +
                "ISNULL(SUM(CASE WHEN Type='Refund' THEN ABS(Amount) ELSE 0 END),0) AS Refund " +
                "FROM Transactions WHERE UserId=@id",
                DataAccess.Param("@id", TargetUserId));
            var s = summary.Rows[0];
            lblTotalTopup.Text = Convert.ToDecimal(s["Topup"]).ToString("N0") + " đ";
            lblTotalSpend.Text = Convert.ToDecimal(s["Spend"]).ToString("N0") + " đ";
            lblTotalRefund.Text = Convert.ToDecimal(s["Refund"]).ToString("N0") + " đ";

            var vms = DataAccess.Query(
                "SELECT vm.*, p.Name AS PlanName FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                "WHERE vm.UserId=@id ORDER BY vm.VmId DESC",
                DataAccess.Param("@id", TargetUserId));
            lblVmCount.Text = vms.Rows.Count.ToString();
            gvMachines.DataSource = vms;
            gvMachines.DataBind();

            gvTx.DataSource = DataAccess.Query(
                "SELECT TOP 10 TransactionId, Type, Amount, Note, CreatedAt FROM Transactions " +
                "WHERE UserId=@id ORDER BY TransactionId DESC",
                DataAccess.Param("@id", TargetUserId));
            gvTx.DataBind();
        }

        protected void btnToggle_Click(object sender, EventArgs e)
        {
            DataAccess.Execute("UPDATE Users SET IsActive=1-IsActive WHERE UserId=@id",
                DataAccess.Param("@id", TargetUserId));
            AuditLog.Write("ToggleUser", TargetUserId.ToString());
            ShowMsg("Đã cập nhật trạng thái tài khoản #" + TargetUserId + ".", true);
            Bind();
        }
    }
}
