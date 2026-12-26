using System;
using System.Data;
using System.Web;

namespace CloudCampus
{
    // Bài học EZYCLOUDX: trạng thái slot + giá theo kỳ dài.
    public static class PlanPricing
    {
        // Cột HasSlot: tổng tài nguyên trống của các Node đang active
        // có đủ cho cấu hình gói hay không (1 = còn slot).
        public const string SlotColumn =
            ", CASE WHEN (SELECT ISNULL(SUM(CpuTotal-CpuUsed),0) FROM Nodes WHERE IsActive=1) >= Plans.CpuCores " +
            "AND (SELECT ISNULL(SUM(RamTotalGb-RamUsedGb),0) FROM Nodes WHERE IsActive=1) >= Plans.RamGb " +
            "AND (SELECT ISNULL(SUM(SsdTotalGb-SsdUsedGb),0) FROM Nodes WHERE IsActive=1) >= Plans.SsdGb " +
            "AND (SELECT ISNULL(SUM(GpuTotal-GpuUsed),0) FROM Nodes WHERE IsActive=1) >= Plans.GpuCount " +
            "THEN 1 ELSE 0 END AS HasSlot ";

        public static bool HasSlot(object dataItem)
        {
            var row = (DataRowView)dataItem;
            return row.Row.Table.Columns.Contains("HasSlot")
                && Convert.ToInt32(row["HasSlot"]) == 1;
        }

        public static string SlotBadge(object dataItem)
        {
            return HasSlot(dataItem)
                ? "<span class=\"badge slot\">Còn slot</span>"
                : "<span class=\"badge noslot\">Hết slot</span>";
        }

        // Giá kỳ 1/3/6/12 tháng, giảm mô phỏng 0/5/10/15%.
        public static string TermPricesText(object dataItem)
        {
            var row = (DataRowView)dataItem;
            decimal perMonth = Convert.ToDecimal(row["PricePerMonth"]);
            int[] months = { 1, 3, 6, 12 };
            int[] discounts = { 0, 5, 10, 15 };
            var parts = new System.Collections.Generic.List<string>();
            for (int i = 0; i < months.Length; i++)
            {
                decimal total = Math.Round(perMonth * months[i] * (100 - discounts[i]) / 100m);
                string label = months[i] + " tháng: <b>" + total.ToString("N0") + " đ</b>";
                if (discounts[i] > 0) label += " (giảm " + discounts[i] + "%)";
                parts.Add(label);
            }
            return "Giá theo kỳ (giảm mô phỏng):<br />" + string.Join("<br />", parts);
        }
    }
}
