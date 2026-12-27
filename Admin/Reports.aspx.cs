using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminReports : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            // Doanh thu ròng theo tháng: trừ hoàn tiền hủy máy (Refund).
            gvMonth.DataSource = DataAccess.Query(
                "SELECT FORMAT(CreatedAt,'yyyy-MM') AS Month, " +
                "SUM(CASE WHEN Type<>'Refund' THEN 1 ELSE 0 END) AS Orders, " +
                "ISNULL(-SUM(Amount),0) AS Revenue " +
                "FROM Transactions WHERE Type IN ('Rent','Renew','DockerGpu','Refund') " +
                "GROUP BY FORMAT(CreatedAt,'yyyy-MM') ORDER BY Month DESC");
            gvMonth.DataBind();
            gvPlan.DataSource = DataAccess.Query(
                "SELECT p.Name, COUNT(*) AS Rentals FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                "GROUP BY p.Name ORDER BY Rentals DESC");
            gvPlan.DataBind();
            gvNode.DataSource = DataAccess.Query("SELECT * FROM Nodes ORDER BY NodeId");
            gvNode.DataBind();
        }
    }
}
