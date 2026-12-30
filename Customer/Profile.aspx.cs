using System;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class CustomerProfile : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Customer);
            if (!IsPostBack) Bind();
        }

        private void Bind()
        {
            // UserId luôn lấy từ session, không nhận từ URL/form (chống IDOR).
            int uid = AuthHelper.CurrentUserId.Value;
            var table = DataAccess.Query(
                "SELECT u.FullName, u.Phone, u.Email, u.CreatedAt, r.Name AS RoleName " +
                "FROM Users u JOIN Roles r ON r.RoleId=u.RoleId WHERE u.UserId=@uid",
                DataAccess.Param("@uid", uid));
            if (table.Rows.Count == 0)
            {
                ShowMsg("Không tìm thấy tài khoản của bạn.", false);
                return;
            }
            var row = table.Rows[0];
            string fullName = Convert.ToString(row["FullName"]);
            string phone = row["Phone"] == DBNull.Value ? "" : Convert.ToString(row["Phone"]);

            txtFullName.Text = fullName;
            txtPhone.Text = phone;
            lblDisplayName.Text = HttpUtility.HtmlEncode(fullName);
            lblPhoneView.Text = string.IsNullOrWhiteSpace(phone) ? "Chưa cập nhật" : HttpUtility.HtmlEncode(phone);
            lblEmail.Text = HttpUtility.HtmlEncode(Convert.ToString(row["Email"]));
            lblRole.Text = HttpUtility.HtmlEncode(Convert.ToString(row["RoleName"]));
            lblCreatedAt.Text = Convert.ToDateTime(row["CreatedAt"]).ToString("dd/MM/yyyy");
            lblInitials.Text = HttpUtility.HtmlEncode(GetInitials(fullName));

            var vmObj = DataAccess.Scalar("SELECT COUNT(*) FROM VirtualMachines WHERE UserId=@uid AND Status<>'Cancelled'", DataAccess.Param("@uid", uid));
            var invObj = DataAccess.Scalar("SELECT COUNT(*) FROM Invoices WHERE UserId=@uid", DataAccess.Param("@uid", uid));
            var balObj = DataAccess.Scalar("SELECT Balance FROM Wallets WHERE UserId=@uid", DataAccess.Param("@uid", uid));
            decimal bal = balObj == null || balObj == DBNull.Value ? 0m : Convert.ToDecimal(balObj);

            lblVmCount.Text = vmObj == null || vmObj == DBNull.Value ? "0" : Convert.ToString(vmObj);
            lblInvoiceCount.Text = invObj == null || invObj == DBNull.Value ? "0" : Convert.ToString(invObj);
            lblBalance.Text = string.Format("{0:N0} đ", bal);
        }

        protected void btnEditToggle_Click(object sender, EventArgs e)
        {
            pnlEdit.Visible = true;
            btnEditToggle.Visible = false;
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            pnlEdit.Visible = false;
            btnEditToggle.Visible = true;
            Bind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string fullName = txtFullName.Text.Trim();
            string phone = txtPhone.Text.Trim();
            if (fullName.Length < 2 || fullName.Length > 100)
            { ShowMsg("Họ tên phải từ 2 đến 100 ký tự.", false); return; }
            if (phone.Length > 0 && !Regex.IsMatch(phone, @"^\+?[0-9 ]{9,15}$"))
            { ShowMsg("Số điện thoại chưa đúng định dạng (9-15 chữ số).", false); return; }

            int changed = DataAccess.Execute(
                "UPDATE Users SET FullName=@name, Phone=@phone WHERE UserId=@uid",
                DataAccess.Param("@name", fullName),
                DataAccess.Param("@phone", phone.Length == 0 ? (object)DBNull.Value : phone),
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            if (changed == 0)
            { ShowMsg("Không cập nhật được hồ sơ.", false); return; }

            Session["UserName"] = fullName;
            AuditLog.Write("UpdateProfile", "Cập nhật họ tên/số điện thoại");
            pnlEdit.Visible = false;
            btnEditToggle.Visible = true;
            ShowMsg("Đã lưu hồ sơ.", true);
            Bind();
        }

        private static string GetInitials(string name)
        {
            if (string.IsNullOrWhiteSpace(name)) return "CC";
            var parts = name.Trim().Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpperInvariant();
            return (parts[parts.Length - 2].Substring(0, 1) + parts[parts.Length - 1].Substring(0, 1)).ToUpperInvariant();
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }
    }
}
