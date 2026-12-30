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
            lnkLogin.Visible = !loggedIn;
            lnkRegister.Visible = !loggedIn;
            lnkUserChip.Visible = loggedIn;
            if (loggedIn)
            {
                // HtmlEncode chống XSS khi hiển thị tên người dùng.
                lblUser.Text = HttpUtility.HtmlEncode(AuthHelper.CurrentUserName) + " (" +
                    HttpUtility.HtmlEncode(AuthHelper.CurrentRole) + ")";
                if (AuthHelper.CurrentRole == Roles.Admin)
                    lnkUserChip.NavigateUrl = "~/Admin/SystemSettings.aspx";
                else if (AuthHelper.CurrentRole == Roles.Technician)
                    lnkUserChip.NavigateUrl = "~/Account/ChangePassword.aspx";
                else
                    lnkUserChip.NavigateUrl = "~/Customer/Profile.aspx";
            }
            else
            {
                lblUser.Text = "";
            }
            phCustomer.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Customer;
            phAdmin.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Admin;
            phTech.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Technician;
            lnkAdminHeader.Visible = loggedIn && AuthHelper.CurrentRole == Roles.Admin;
            lnkHeaderCart.Visible = !loggedIn || AuthHelper.CurrentRole == Roles.Customer;
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);
            if (lnkHeaderCart.Visible)
            {
                int count = CartService.Count;
                lblHeaderCartBadge.Visible = count > 0;
                lblHeaderCartBadge.Text = count > 99 ? "99+" : count.ToString();
            }
        }
    }
}
