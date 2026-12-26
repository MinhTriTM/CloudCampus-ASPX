using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class TechNodes : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Technician, Roles.Admin);
            gv.DataSource = DataAccess.Query("SELECT * FROM Nodes ORDER BY NodeId");
            gv.DataBind();
        }
    }
}
