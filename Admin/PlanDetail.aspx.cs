using System;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class AdminPlanDetail : Page
    {
        private int PlanId
        {
            get
            {
                int id;
                return int.TryParse(Request.QueryString["id"], out id) ? id : 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack) Bind();
        }

        private void ShowMsg(string text, bool ok)
        {
            lblMsg.Visible = true;
            lblMsg.CssClass = ok ? "msg-ok" : "msg-error";
            lblMsg.Text = HttpUtility.HtmlEncode(text);
        }

        private void Bind()
        {
            var dt = DataAccess.Query("SELECT * FROM Plans WHERE PlanId=@id",
                DataAccess.Param("@id", PlanId));
            if (dt.Rows.Count == 0)
            {
                pnlForm.Visible = false;
                lblPlanId.Text = "—";
                ShowMsg("Không tìm thấy gói dịch vụ.", false);
                return;
            }

            var r = dt.Rows[0];
            pnlForm.Visible = true;
            lblPlanId.Text = "<code class=\"mono vm-code\" style=\"vertical-align:middle\">" +
                HttpUtility.HtmlEncode(EntityCode.PlanCode(PlanId)) + "</code>";
            txtName.Text = Convert.ToString(r["Name"]);
            string cat = Convert.ToString(r["Category"]);
            if (ddlCategory.Items.FindByValue(cat) != null) ddlCategory.SelectedValue = cat;
            string cycle = PlanPricing.NormalizeCycle(r["BillingCycle"]);
            ddlBillingCycle.SelectedValue = cycle;
            txtCpuCores.Text = Convert.ToString(r["CpuCores"]);
            txtRamGb.Text = Convert.ToString(r["RamGb"]);
            txtSsdGb.Text = Convert.ToString(r["SsdGb"]);
            txtGpuCount.Text = Convert.ToString(r["GpuCount"]);
            decimal price = Convert.ToDecimal(r["PricePerMonth"]);
            int sale = PlanPricing.ClampSale(r["SalePercent"]);
            txtPricePerHour.Text = Convert.ToDecimal(r["PricePerHour"]).ToString("0");
            txtPricePerMonth.Text = price.ToString("0");
            txtSalePercent.Text = sale.ToString();
            txtDescription.Text = r["Description"] == DBNull.Value ? "" : Convert.ToString(r["Description"]);
            bool isActive = Convert.ToBoolean(r["IsActive"]);
            chkIsActive.Checked = isActive;
            btnDelete.Text = isActive ? "Ngừng bán gói" : "Mở bán lại";
            btnDelete.CssClass = isActive ? "btn ghost" : "btn secondary";
            UpdatePreview(price, sale, cycle);
        }

        private void UpdatePreview(decimal original, int sale, string cycle)
        {
            decimal finalPrice = PlanPricing.EffectivePrice(original, sale);
            string unit = cycle == "Yearly" ? "đ/năm" : "đ/tháng";
            lblPreviewPrice.Text = finalPrice.ToString("N0") + " " + unit;
            lblPreviewSale.Text = sale > 0
                ? "<span class=\"pl-sale-badge\">SALE -" + sale + "%</span>"
                : "<span class=\"badge stopped\">Không sale</span>";
        }

        private static bool TryNonNegativeInt(object value, out int result)
        {
            return int.TryParse(Convert.ToString(value), out result) && result >= 0;
        }

        private static bool TryNonNegativeDecimal(object value, out decimal result)
        {
            return decimal.TryParse(Convert.ToString(value), System.Globalization.NumberStyles.Number, System.Globalization.CultureInfo.InvariantCulture, out result) && result >= 0;
        }

        private static bool IsValidCategory(string category)
        {
            return category == "VPS" || category == "GPU" ||
                   category == "Storage" || category == "API";
        }

        private static bool TrySalePercent(object value, out int pct)
        {
            return int.TryParse(Convert.ToString(value), out pct) && pct >= 0 && pct <= 90;
        }

        protected void btnSave_Click(object sender, EventArgs e)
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
                ShowMsg("Dữ liệu không hợp lệ: kiểm tra tên, giá không âm và Sale từ 0 đến 90%.", false);
                return;
            }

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
                DataAccess.Param("@Description", desc.Length == 0 ? (object)DBNull.Value : desc),
                DataAccess.Param("@IsActive", chkIsActive.Checked),
                DataAccess.Param("@id", PlanId));

            AuditLog.Write("AdminUpdate", "Plans " + PlanId + " (sale " + salePct + "%)");
            UpdatePreview(priceMonth, salePct, cycle);
            ShowMsg("Đã lưu thay đổi gói #" + PlanId + ".", true);
        }

        protected void btnDelete_Click(object sender, EventArgs e)
        {
            // Chính sách không xóa cứng: chỉ chuyển trạng thái IsActive.
            DataAccess.Execute("UPDATE Plans SET IsActive = CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE PlanId=@id",
                DataAccess.Param("@id", PlanId));
            string code = EntityCode.PlanCode(PlanId);
            AuditLog.Write("TogglePlanStatus", code);
            ShowMsg("Đã cập nhật trạng thái gói " + code + " (lưu trữ an toàn, không xóa dữ liệu).", true);
            Bind();
        }
    }
}
