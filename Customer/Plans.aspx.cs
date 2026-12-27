using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerPlans : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { if (!IsPostBack) { RequestToken.Get(ViewState); /* seed token ở GET: bấm đúp dùng chung token */ Bind(""); } }
        private void Bind(string keyword)
        {
            rptPlans.DataSource = DataAccess.Query(
                "SELECT Plans.*" + PlanPricing.SlotColumn + "FROM Plans WHERE IsActive=1 AND (@cat='' OR Category=@cat) " +
                "AND (@kw='' OR Name LIKE '%' + @kw + '%' OR Description LIKE '%' + @kw + '%') ORDER BY PricePerMonth",
                DataAccess.Param("@cat", ddlCategory.SelectedValue),
                DataAccess.Param("@kw", keyword));
            rptPlans.DataBind();
        }
        protected string SlotBadge(object item) { return PlanPricing.SlotBadge(item); }
        protected bool HasSlot(object item) { return PlanPricing.HasSlot(item); }
        protected string TermPrices(object item) { return PlanPricing.TermPricesText(item); }
        protected void btnSearch_Click(object sender, EventArgs e) { Bind(txtSearch.Text.Trim()); }
        protected void rptPlans_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            AuthHelper.RequireRole(Roles.Customer);
            if (e.CommandName != "Rent") return;
            int months; int.TryParse(((TextBox)e.Item.FindControl("txtMonths")).Text, out months);
            if (months < 1 || months > 12) months = 1;
            var coupon = ((TextBox)e.Item.FindControl("txtCoupon")).Text;
            var error = ProvisioningService.RentMachine(AuthHelper.CurrentUserId.Value,
                Convert.ToInt32(e.CommandArgument), months, "Ubuntu 22.04", coupon,
                RequestToken.Get(ViewState));
            if (error == null || RequestToken.IsDuplicateMessage(error))
                RequestToken.Rotate(ViewState);
            lblMsg.Visible = true;
            lblMsg.CssClass = error == null ? "msg-ok" : "msg-error";
            lblMsg.Text = error ?? "Thuê máy thành công! Xem ở trang Máy của tôi.";
        }
    }
}
