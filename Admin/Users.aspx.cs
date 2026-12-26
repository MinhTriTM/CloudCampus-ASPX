using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminUsers : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Admin); if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gv.DataSource = DataAccess.Query(
                "SELECT u.*, r.Name AS RoleName FROM Users u JOIN Roles r ON r.RoleId=u.RoleId ORDER BY u.UserId");
            gv.DataBind();
        }
        protected void gv_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Toggle") return;
            DataAccess.Execute("UPDATE Users SET IsActive=1-IsActive WHERE UserId=@id",
                DataAccess.Param("@id", Convert.ToInt32(e.CommandArgument)));
            AuditLog.Write("ToggleUser", e.CommandArgument.ToString());
            Bind();
        }
    }
}
