using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminPlans : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack)
            {
                var added = Request.QueryString["added"];
                if (!string.IsNullOrWhiteSpace(added))
                    ShowMsg("Đã thêm gói mới: " + added + ".", true);
                Bind();
            }
        }

        private void Bind()
        { gv.DataSource = DataAccess.Query("SELECT * FROM Plans ORDER BY BillingCycle, PricePerMonth, PlanId"); gv.DataBind(); }

        protected string FormatSalePrice(object priceObj, object saleObj, object cycleObj)
        {
            decimal original = Convert.ToDecimal(priceObj);
            int sale = PlanPricing.ClampSale(saleObj);
            string cycle = PlanPricing.NormalizeCycle(cycleObj);
            string suffix = cycle == "Yearly" ? "/năm" : "/tháng";
            decimal finalPrice = PlanPricing.EffectivePrice(original, sale);
            if (sale > 0)
                return "<span style=\"color:var(--primary)\">" + finalPrice.ToString("N0") + " đ" + suffix + "</span> <span class=\"badge running\">-" + sale + "%</span>";
            return finalPrice.ToString("N0") + " đ" + suffix;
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
            return decimal.TryParse(Convert.ToString(value), out result) && result >= 0;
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

        protected void gv_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            DataAccess.Execute("DELETE FROM Plans WHERE PlanId=@id",
                DataAccess.Param("@id", Convert.ToInt32(e.Keys[0])));
            AuditLog.Write("AdminDelete", "Plans " + e.Keys[0]);
            Bind();
        }
    }
}
