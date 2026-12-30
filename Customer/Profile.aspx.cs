using System;
using System.Data;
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
            var table = DataAccess.Query(
                "SELECT u.FullName, u.Phone, u.Email, u.CreatedAt, r.Name AS RoleName " +
                "FROM Users u JOIN Roles r ON r.RoleId=u.RoleId WHERE u.UserId=@uid",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            if (table.Rows.Count == 0)
            {
                ShowMsg("Không tìm thấy tài khoản của bạn.", false);
                btnSave.Enabled = false;
                return;
            }
            var row = table.Rows[0];
            txtFullName.Text = Convert.ToString(row["FullName"]);
            txtPhone.Text = row["Phone"] == DBNull.Value ? "" : Convert.ToString(row["Phone"]);
            lblEmail.Text = HttpUtility.HtmlEncode(Convert.ToString(row["Email"]));
            lblRole.Text = HttpUtility.HtmlEncode(Convert.ToString(row["RoleName"]));
            lblCreatedAt.Text = Convert.ToDateTime(row["CreatedAt"]).ToString("dd/MM/yyyy");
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
            ShowMsg("Đã lưu hồ sơ.", true);
            Bind();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            AuditLog.Write("Logout", AuthHelper.CurrentUserName);
            AuthHelper.SignOut();
            Response.Redirect("~/Default.aspx");
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }
    }
}
