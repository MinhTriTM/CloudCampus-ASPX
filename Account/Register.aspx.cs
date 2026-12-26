using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class Register : Page
    {

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (txtPassword.Text.Length < 8)
            { lblError.Text = "Mật khẩu tối thiểu 8 ký tự."; lblError.Visible = true; return; }
            var exists = DataAccess.Scalar("SELECT COUNT(*) FROM Users WHERE Email=@e",
                DataAccess.Param("@e", txtEmail.Text.Trim()));
            if (Convert.ToInt32(exists) > 0)
            { lblError.Text = "Email đã được đăng ký."; lblError.Visible = true; return; }
            var userId = Convert.ToInt32(DataAccess.Scalar(
                "INSERT INTO Users(RoleId,FullName,Email,PasswordHash) OUTPUT INSERTED.UserId " +
                "VALUES((SELECT RoleId FROM Roles WHERE Name='Customer'),@name,@email,@hash)",
                DataAccess.Param("@name", txtName.Text.Trim()),
                DataAccess.Param("@email", txtEmail.Text.Trim()),
                DataAccess.Param("@hash", PasswordHasher.Hash(txtPassword.Text))));
            WalletService.EnsureWallet(userId);
            AuthHelper.SignIn(userId, txtName.Text.Trim(), Roles.Customer);
            AuditLog.Write("Register", txtEmail.Text.Trim());
            Response.Redirect("~/Customer/Plans.aspx");
        }
    }
}
