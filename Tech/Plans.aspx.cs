using System;
using System.Web.UI;

namespace CloudCampus
{
    public partial class TechPlans : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Technician, Roles.Admin);
            if (!IsPostBack)
            {
                gvPlans.DataSource = DataAccess.Query(
                    "SELECT Plans.*" + PlanPricing.SlotColumn +
                    ", (SELECT COUNT(*) FROM VirtualMachines vm WHERE vm.PlanId=Plans.PlanId AND vm.Status='Running') AS ActiveVms " +
                    "FROM Plans ORDER BY BillingCycle, PricePerMonth, PlanId");
                gvPlans.DataBind();
            }
        }

        protected string FormatFinal(object priceObj, object saleObj, object cycleObj)
        {
            decimal final = PlanPricing.EffectivePrice(Convert.ToDecimal(priceObj), PlanPricing.ClampSale(saleObj));
            string unit = PlanPricing.NormalizeCycle(cycleObj) == "Yearly" ? "đ/năm" : "đ/tháng";
            return final.ToString("N0") + " " + unit;
        }
    }
}
