using System;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class AdminPlanAdd : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        private static bool TryNonNegativeInt(object value, out int result)
        {
            return int.TryParse(Convert.ToString(value), out result) && result >= 0;
        }

        private static bool TryNonNegativeDecimal(object value, out decimal result)
        {
            return decimal.TryParse(Convert.ToString(value), System.Globalization.NumberStyles.Number, System.Globalization.CultureInfo.InvariantCulture, out result) && result >= 0;
        }

        private static bool TrySalePercent(object value, out int pct)
        {
            return int.TryParse(Convert.ToString(value), out pct) && pct >= 0 && pct <= 90;
        }

        private static bool IsValidCategory(string category)
        {
            return category == "VPS" || category == "GPU" ||
                   category == "Storage" || category == "API";
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            int cpu, ram, ssd, gpu, salePct; decimal priceHour, priceMonth;
            var name = txtName.Text.Trim();
            var category = ddlCategory.SelectedValue;
            var cycle = PlanPricing.NormalizeCycle(ddlBillingCycle.SelectedValue);
            var desc = txtDescription.Text.Trim();
            if (name.Length == 0 || !IsValidCategory(category) ||
                !TryNonNegativeInt(txtCpuCores.Text, out cpu) ||
                !TryNonNegativeInt(txtRamGb.Text, out ram) ||
                !TryNonNegativeInt(txtSsdGb.Text, out ssd) ||
                !TryNonNegativeInt(txtGpuCount.Text, out gpu) ||
                !TryNonNegativeDecimal(txtPricePerHour.Text, out priceHour) ||
                !TryNonNegativeDecimal(txtPricePerMonth.Text, out priceMonth) ||
                !TrySalePercent(txtSalePercent.Text, out salePct))
            {
                ShowMsg("Dữ liệu gói không hợp lệ: kiểm tra tên, giá không âm và Sale từ 0 đến 90%.", false);
                return;
            }

            string planStatus = PlanPricing.NormalizePlanStatus(ddlPlanStatus.SelectedValue, true);
            bool isActive = planStatus == "Active";

            int newPlanId = Convert.ToInt32(DataAccess.Scalar(
                "INSERT INTO Plans(Name,Category,BillingCycle,CpuCores,RamGb,SsdGb,GpuCount,PricePerHour,PricePerMonth,SalePercent,Description,PlanStatus,IsActive) " +
                "OUTPUT INSERTED.PlanId " +
                "VALUES(@Name,@Category,@Cycle,@CpuCores,@RamGb,@SsdGb,@GpuCount,@PricePerHour,@PricePerMonth,@SalePercent,@Description,@Status,@Active)",
                DataAccess.Param("@Name", name), DataAccess.Param("@Category", category),
                DataAccess.Param("@Cycle", cycle),
                DataAccess.Param("@CpuCores", cpu), DataAccess.Param("@RamGb", ram),
                DataAccess.Param("@SsdGb", ssd), DataAccess.Param("@GpuCount", gpu),
                DataAccess.Param("@PricePerHour", priceHour), DataAccess.Param("@PricePerMonth", priceMonth),
                DataAccess.Param("@SalePercent", salePct),
                DataAccess.Param("@Description", desc.Length == 0 ? (object)DBNull.Value : desc),
                DataAccess.Param("@Status", planStatus),
                DataAccess.Param("@Active", isActive)));
            string planCode = EntityCode.PlanCode(newPlanId);
            AuditLog.Write("AdminAdd", "Plans " + planCode + " " + name + " (" + cycle + ", sale " + salePct + "%)");
            Response.Redirect("Plans.aspx?added=" + HttpUtility.UrlEncode(name) + "&code=" + HttpUtility.UrlEncode(planCode), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
