using System;
using System.Data;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            try
            {
                // Bảng giá lấy trực tiếp từ CSDL (gói đang bật), nhóm theo loại.
                rptPlans.DataSource = DataAccess.Query(
                    "SELECT Plans.*" + PlanPricing.SlotColumn + "FROM Plans WHERE IsActive=1 ORDER BY Category, PricePerMonth");
                rptPlans.DataBind();
            }
            catch (Exception)
            {
                // CSDL chưa sẵn sàng: trang chủ vẫn mở được, chỉ ẩn bảng giá.
                lblMsg.Text = "Chưa tải được bảng giá. Hãy chạy script Database/CloudCampus.sql rồi tải lại trang.";
                lblMsg.Visible = true;
            }
        }

        protected string SlotBadge(object item) { return PlanPricing.SlotBadge(item); }
        protected string TermPrices(object item) { return PlanPricing.TermPricesText(item); }

        // Dòng thông số gọn theo loại gói, bỏ thành phần bằng 0.
        protected string SpecText(object dataItem)
        {
            var row = (DataRowView)dataItem;
            var parts = new System.Collections.Generic.List<string>();
            int cpu = Convert.ToInt32(row["CpuCores"]);
            int ram = Convert.ToInt32(row["RamGb"]);
            int ssd = Convert.ToInt32(row["SsdGb"]);
            int gpu = Convert.ToInt32(row["GpuCount"]);
            if (cpu > 0) parts.Add(cpu + " vCPU");
            if (ram > 0) parts.Add(ram + " GB RAM");
            if (ssd > 0) parts.Add(ssd + " GB SSD");
            if (gpu > 0) parts.Add(gpu + " GPU");
            return HttpUtility.HtmlEncode(string.Join(" · ", parts));
        }

        // GPU tính theo giờ là chính; gói khác theo tháng, kèm giá giờ nếu có.
        protected string PriceText(object dataItem)
        {
            var row = (DataRowView)dataItem;
            decimal perHour = Convert.ToDecimal(row["PricePerHour"]);
            decimal perMonth = Convert.ToDecimal(row["PricePerMonth"]);
            string category = Convert.ToString(row["Category"]);
            if (category == "GPU" && perHour > 0)
                return string.Format("{0:N0}₫ <small>/ giờ</small>", perHour);
            string text = string.Format("{0:N0}₫ <small>/ tháng</small>", perMonth);
            if (perHour > 0)
                text += string.Format("<br /><small>hoặc {0:N0}₫/giờ</small>", perHour);
            return text;
        }
    }
}
