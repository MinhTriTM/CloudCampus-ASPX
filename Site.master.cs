using System;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var loggedIn = AuthHelper.IsLoggedIn;
            btnLogout.Visible = loggedIn;
            lnkChangePassword.Visible = loggedIn;
            lnkLogin.Visible = !loggedIn;
            lnkRegister.Visible = !loggedIn;
            // HtmlEncode chống XSS khi hiển thị tên người dùng.
            lblUser.Text = loggedIn
                ? HttpUtility.HtmlEncode(AuthHelper.CurrentUserName) + " (" +
                  HttpUtility.HtmlEncode(AuthHelper.CurrentRole) + ") · "
                : "";
            phCustomer.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Customer;
            phAdmin.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Admin;
            phTech.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Technician;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            AuditLog.Write("Logout", AuthHelper.CurrentUserName);
            AuthHelper.SignOut();
            Response.Redirect("~/Default.aspx");
        }
    }
}
