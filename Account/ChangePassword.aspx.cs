using System;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class ChangePassword : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Mọi vai trò đã đăng nhập đều đổi được mật khẩu của chính mình.
            AuthHelper.RequireRole(Roles.Admin, Roles.Technician, Roles.Customer);
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        protected void btnChange_Click(object sender, EventArgs e)
        {
            if (txtNew.Text.Length < 8)
            { ShowMsg("Mật khẩu mới tối thiểu 8 ký tự.", false); return; }
            if (txtNew.Text != txtConfirm.Text)
            { ShowMsg("Mật khẩu mới nhập lại chưa khớp.", false); return; }
            if (txtNew.Text == txtCurrent.Text)
            { ShowMsg("Mật khẩu mới phải khác mật khẩu hiện tại.", false); return; }

            // Chỉ lấy hash của đúng người đang đăng nhập trong session,
            // không nhận UserId từ form/URL nên không đổi được mật khẩu người khác.
            var rows = DataAccess.Query(
                "SELECT PasswordHash FROM Users WHERE UserId=@id AND IsActive=1",
                DataAccess.Param("@id", AuthHelper.CurrentUserId.Value));
            if (rows.Rows.Count == 0)
            { ShowMsg("Tài khoản không còn hoạt động.", false); return; }
            if (!PasswordHasher.Verify(txtCurrent.Text, rows.Rows[0]["PasswordHash"].ToString()))
            {
                AuditLog.Write("ChangePasswordFailed", "Sai mật khẩu hiện tại");
                ShowMsg("Mật khẩu hiện tại không đúng.", false);
                return;
            }

            DataAccess.Execute(
                "UPDATE Users SET PasswordHash=@hash, FailedLoginCount=0, LockedUntil=NULL WHERE UserId=@id",
                DataAccess.Param("@hash", PasswordHasher.Hash(txtNew.Text)),
                DataAccess.Param("@id", AuthHelper.CurrentUserId.Value));
            // Audit log chỉ ghi hành động, tuyệt đối không ghi mật khẩu/hash.
            AuditLog.Write("ChangePassword", "Đổi mật khẩu thành công");
            txtCurrent.Text = txtNew.Text = txtConfirm.Text = "";
            ShowMsg("Đã đổi mật khẩu thành công.", true);
        }
    }
}
