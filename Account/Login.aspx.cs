using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class Login : Page
    {

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            var email = txtEmail.Text.Trim();
            var rows = DataAccess.Query(
                "SELECT u.*, r.Name AS RoleName FROM Users u JOIN Roles r ON r.RoleId=u.RoleId " +
                "WHERE u.Email=@email AND u.IsActive=1", DataAccess.Param("@email", email));
            if (rows.Rows.Count == 0) { ShowError(); return; }
            var u = rows.Rows[0];
            if (u["LockedUntil"] != DBNull.Value &&
                Convert.ToDateTime(u["LockedUntil"]) > DateTime.Now)
            { lblError.Text = "Tài khoản tạm khóa do đăng nhập sai nhiều lần. Thử lại sau."; lblError.Visible = true; return; }
            if (!PasswordHasher.Verify(txtPassword.Text, u["PasswordHash"].ToString()))
            {
                // Khóa 15 phút sau 5 lần sai liên tiếp.
                DataAccess.Execute(
                    "UPDATE Users SET FailedLoginCount=FailedLoginCount+1, " +
                    "LockedUntil=CASE WHEN FailedLoginCount+1>=5 THEN DATEADD(MINUTE,15,GETDATE()) ELSE LockedUntil END " +
                    "WHERE UserId=@id", DataAccess.Param("@id", Convert.ToInt32(u["UserId"])));
                ShowError(); return;
            }
            DataAccess.Execute("UPDATE Users SET FailedLoginCount=0, LockedUntil=NULL WHERE UserId=@id",
                DataAccess.Param("@id", Convert.ToInt32(u["UserId"])));
            AuthHelper.SignIn(Convert.ToInt32(u["UserId"]), u["FullName"].ToString(), u["RoleName"].ToString());
            AuditLog.Write("Login", email);
            var ret = Request.QueryString["returnUrl"];
            bool safeLocal = !string.IsNullOrEmpty(ret) && ret.StartsWith("/") && !ret.StartsWith("//");
            Response.Redirect(safeLocal ? ret : "~/Default.aspx");
        }
        private void ShowError()
        { lblError.Text = "Email hoặc mật khẩu không đúng."; lblError.Visible = true; }
    }
}
