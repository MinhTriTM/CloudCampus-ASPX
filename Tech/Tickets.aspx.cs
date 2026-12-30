using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class TechTickets : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Technician, Roles.Admin);
            bool isAdmin = AuthHelper.CurrentRole == Roles.Admin;
            phAdminNav.Visible = isAdmin;
            phTechNav.Visible = !isAdmin;
            if (!IsPostBack) Bind();
        }
        private void Bind()
        {
            gv.DataSource = DataAccess.Query("SELECT * FROM SupportTickets ORDER BY TicketId DESC");
            gv.DataBind();
        }
        protected void gv_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            var status = e.CommandName == "Take" ? "InProgress" : "Resolved";
            DataAccess.Execute(
                "UPDATE SupportTickets SET Status=@s, AssignedTo=@uid, UpdatedAt=GETDATE() WHERE TicketId=@id",
                DataAccess.Param("@s", status),
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value),
                DataAccess.Param("@id", Convert.ToInt32(e.CommandArgument)));
            AuditLog.Write("Ticket" + status, e.CommandArgument.ToString());
            Bind();
        }
    }
}
