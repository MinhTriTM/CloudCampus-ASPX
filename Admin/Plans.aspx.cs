using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminPlans : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Admin); if (!IsPostBack) Bind(); }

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
            { ShowMsg("Dữ liệu gói không hợp lệ: kiểm tra tên, giá không âm và Sale từ 0 đến 90%.", false); return; }

            DataAccess.Execute(
                "INSERT INTO Plans(Name,Category,BillingCycle,CpuCores,RamGb,SsdGb,GpuCount,PricePerHour,PricePerMonth,SalePercent,Description) " +
                "VALUES(@Name,@Category,@Cycle,@CpuCores,@RamGb,@SsdGb,@GpuCount,@PricePerHour,@PricePerMonth,@SalePercent,@Description)",
                DataAccess.Param("@Name", name), DataAccess.Param("@Category", category),
                DataAccess.Param("@Cycle", cycle),
                DataAccess.Param("@CpuCores", cpu), DataAccess.Param("@RamGb", ram),
                DataAccess.Param("@SsdGb", ssd), DataAccess.Param("@GpuCount", gpu),
                DataAccess.Param("@PricePerHour", priceHour), DataAccess.Param("@PricePerMonth", priceMonth),
                DataAccess.Param("@SalePercent", salePct),
                DataAccess.Param("@Description", desc.Length == 0 ? (object)DBNull.Value : desc));
            AuditLog.Write("AdminAdd", "Plans " + name + " (" + cycle + ", sale " + salePct + "%)");
            ShowMsg("Đã thêm gói " + name + " (" + (cycle == "Yearly" ? "Gói năm" : "Gói tháng") + ").", true);
            Bind();
        }

        protected void btnApplySale_Click(object sender, EventArgs e)
        {
            int pct;
            if (!TrySalePercent(txtBulkSale.Text, out pct))
            { ShowMsg("Mức Sale phải là số nguyên từ 0 đến 90.", false); return; }

            string target = ddlSaleTarget.SelectedValue;
            int rows;
            if (target == "ALL_MONTHLY")
                rows = DataAccess.Execute("UPDATE Plans SET SalePercent=@pct WHERE BillingCycle='Monthly'", DataAccess.Param("@pct", pct));
            else if (target == "ALL_YEARLY")
                rows = DataAccess.Execute("UPDATE Plans SET SalePercent=@pct WHERE BillingCycle='Yearly'", DataAccess.Param("@pct", pct));
            else
                rows = DataAccess.Execute("UPDATE Plans SET SalePercent=@pct", DataAccess.Param("@pct", pct));

            AuditLog.Write("AdminBulkSale", target + " -> " + pct + "% (" + rows + " plans)");
            ShowMsg("Đã cập nhật Sale " + pct + "% cho " + rows + " gói (giá gốc vẫn được giữ nguyên).", true);
            Bind();
        }

        protected void gv_RowEditing(object sender, GridViewEditEventArgs e)
        { gv.EditIndex = e.NewEditIndex; Bind(); }

        protected void gv_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        { gv.EditIndex = -1; Bind(); }

        protected void gv_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int cpu, ram, ssd, gpu, salePct; decimal priceHour, priceMonth;
            var name = Convert.ToString(e.NewValues["Name"]).Trim();
            var category = Convert.ToString(e.NewValues["Category"]).Trim();
            var cycleRaw = Convert.ToString(e.NewValues["BillingCycle"]).Trim();
            var cycle = PlanPricing.NormalizeCycle(cycleRaw);
            var description = Convert.ToString(e.NewValues["Description"]).Trim();
            var isActive = e.NewValues["IsActive"] != null && Convert.ToBoolean(e.NewValues["IsActive"]);
            if (name.Length == 0 || !IsValidCategory(category) ||
                (!string.Equals(cycleRaw, "Monthly", StringComparison.OrdinalIgnoreCase) &&
                 !string.Equals(cycleRaw, "Yearly", StringComparison.OrdinalIgnoreCase)) ||
                !TryNonNegativeInt(e.NewValues["CpuCores"], out cpu) ||
                !TryNonNegativeInt(e.NewValues["RamGb"], out ram) ||
                !TryNonNegativeInt(e.NewValues["SsdGb"], out ssd) ||
                !TryNonNegativeInt(e.NewValues["GpuCount"], out gpu) ||
                !TryNonNegativeDecimal(e.NewValues["PricePerHour"], out priceHour) ||
                !TryNonNegativeDecimal(e.NewValues["PricePerMonth"], out priceMonth) ||
                !TrySalePercent(e.NewValues["SalePercent"], out salePct))
            {
                // Giữ nguyên chế độ sửa để admin sửa lại, không ghi dữ liệu sai vào DB.
                ShowMsg("Dữ liệu gói không hợp lệ: kiểm tra tên, Category (VPS/GPU/Storage/API), Chu kỳ (Monthly/Yearly), giá không âm và Sale 0-90%.", false);
                e.Cancel = true;
                return;
            }

            var planId = Convert.ToInt32(e.Keys[0]);
            DataAccess.Execute(
                "UPDATE Plans SET Name=@Name, Category=@Category, BillingCycle=@Cycle, CpuCores=@CpuCores, RamGb=@RamGb, " +
                "SsdGb=@SsdGb, GpuCount=@GpuCount, PricePerHour=@PricePerHour, PricePerMonth=@PricePerMonth, " +
                "SalePercent=@SalePercent, Description=@Description, IsActive=@IsActive WHERE PlanId=@id",
                DataAccess.Param("@Name", name), DataAccess.Param("@Category", category),
                DataAccess.Param("@Cycle", cycle),
                DataAccess.Param("@CpuCores", cpu), DataAccess.Param("@RamGb", ram),
                DataAccess.Param("@SsdGb", ssd), DataAccess.Param("@GpuCount", gpu),
                DataAccess.Param("@PricePerHour", priceHour), DataAccess.Param("@PricePerMonth", priceMonth),
                DataAccess.Param("@SalePercent", salePct),
                DataAccess.Param("@Description", description.Length == 0 ? (object)DBNull.Value : description),
                DataAccess.Param("@IsActive", isActive), DataAccess.Param("@id", planId));
            AuditLog.Write("AdminUpdate", "Plans " + planId + " (sale " + salePct + "%)");
            gv.EditIndex = -1;
            ShowMsg("Đã cập nhật gói #" + planId + ".", true);
            Bind();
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
