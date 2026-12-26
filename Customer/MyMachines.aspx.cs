using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class MyMachines : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Customer); if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gv.DataSource = DataAccess.Query(
                "SELECT vm.*, p.Name AS PlanName FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                "WHERE vm.UserId=@uid ORDER BY vm.VmId DESC",
                DataAccess.Param("@uid", AuthHelper.CurrentUserId.Value));
            gv.DataBind();
        }
        protected void gv_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            var vmId = Convert.ToInt32(e.CommandArgument); string error = null;
            if (e.CommandName == "Start") ProvisioningService.SetStatus(AuthHelper.CurrentUserId.Value, vmId, "Running");
            else if (e.CommandName == "Stop") ProvisioningService.SetStatus(AuthHelper.CurrentUserId.Value, vmId, "Stopped");
            else if (e.CommandName == "Renew") error = ProvisioningService.RenewMachine(AuthHelper.CurrentUserId.Value, vmId, 1);
            else if (e.CommandName == "Cancel") error = ProvisioningService.CancelMachine(AuthHelper.CurrentUserId.Value, vmId);
            lblMsg.Visible = error != null; lblMsg.CssClass = "msg-error"; lblMsg.Text = error;
            Bind();
        }
    }
}
