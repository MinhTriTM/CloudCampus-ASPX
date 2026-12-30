using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class CustomerPlans : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                RequestToken.Get(ViewState); /* seed token ở GET: bấm đúp dùng chung token */
                Bind("");
            }
            UpdateCartBadge();
        }
        private void UpdateCartBadge()
        {
            int c = CartService.Count;
            lblCartCount.Text = c > 0 ? " (" + c + ")" : "";
        }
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

        protected string CategorySlug(object catObj)
        {
            var cat = (Convert.ToString(catObj) ?? "").Trim().ToLowerInvariant();
            if (cat == "gpu" || cat == "vps" || cat == "storage" || cat == "api") return cat;
            return "vps";
        }

        protected string CategoryIcon(object catObj)
        {
            switch (CategorySlug(catObj))
            {
                case "gpu":
                    return "<svg width=\"13\" height=\"13\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><polygon points=\"13 2 3 14 12 14 11 22 21 10 12 10 13 2\"/></svg>";
                case "storage":
                    return "<svg width=\"13\" height=\"13\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><ellipse cx=\"12\" cy=\"5\" rx=\"9\" ry=\"3\"/><path d=\"M21 12c0 1.66-4 3-9 3s-9-1.34-9-3\"/><path d=\"M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5\"/></svg>";
                case "api":
                    return "<svg width=\"13\" height=\"13\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><polyline points=\"16 18 22 12 16 6\"/><polyline points=\"8 6 2 12 8 18\"/></svg>";
                default:
                    return "<svg width=\"13\" height=\"13\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"2\" y=\"3\" width=\"20\" height=\"7\" rx=\"2\"/><rect x=\"2\" y=\"14\" width=\"20\" height=\"7\" rx=\"2\"/></svg>";
            }
        }
        protected void btnSearch_Click(object sender, EventArgs e) { Bind(txtSearch.Text.Trim()); }
        protected void rptPlans_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int planId = Convert.ToInt32(e.CommandArgument);
            int months; int.TryParse(((TextBox)e.Item.FindControl("txtMonths")).Text, out months);
            if (months < 1 || months > 12) months = 1;
            var coupon = ((TextBox)e.Item.FindControl("txtCoupon")).Text;

            if (e.CommandName == "AddToCart")
            {
                AuthHelper.RequireRole(Roles.Customer);
                var dt = DataAccess.Query(
                    "SELECT PlanId, Name, Category, PricePerMonth FROM Plans WHERE PlanId=@pid AND IsActive=1",
                    DataAccess.Param("@pid", planId));
                if (dt.Rows.Count == 0)
                {
                    lblMsg.Visible = true;
                    lblMsg.CssClass = "msg-error";
                    lblMsg.Text = "Không tìm thấy gói dịch vụ.";
                    return;
                }
                var row = dt.Rows[0];
                CartService.Add(new CartItem
                {
                    PlanId = planId,
                    PlanName = Convert.ToString(row["Name"]),
                    Category = Convert.ToString(row["Category"]),
                    PricePerMonth = Convert.ToDecimal(row["PricePerMonth"]),
                    Months = months,
                    CouponCode = coupon,
                    OsName = "Ubuntu 22.04"
                });
                UpdateCartBadge();
                lblMsg.Visible = true;
                lblMsg.CssClass = "msg-ok";
                lblMsg.Text = "Đã thêm \"" + HttpUtility.HtmlEncode(Convert.ToString(row["Name"])) + "\" (" + months + " tháng) vào giỏ hàng.";
                return;
            }

            AuthHelper.RequireRole(Roles.Customer);
            if (e.CommandName != "Rent") return;
            var error = ProvisioningService.RentMachine(AuthHelper.CurrentUserId.Value,
                planId, months, "Ubuntu 22.04", coupon,
                RequestToken.Get(ViewState));
            if (error == null || RequestToken.IsDuplicateMessage(error))
                RequestToken.Rotate(ViewState);
            lblMsg.Visible = true;
            lblMsg.CssClass = error == null ? "msg-ok" : "msg-error";
            lblMsg.Text = error ?? "Thuê máy thành công! Xem ở trang Máy của tôi.";
        }
    }
}
