using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminDashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            lblUsers.Text = DataAccess.Scalar("SELECT COUNT(*) FROM Users").ToString();
            lblVms.Text = DataAccess.Scalar("SELECT COUNT(*) FROM VirtualMachines WHERE Status='Running'").ToString();
            lblRevenue.Text = string.Format("{0:N0} đ",
                DataAccess.Scalar("SELECT ISNULL(-SUM(Amount),0) FROM Transactions " +
                "WHERE Type IN ('Rent','Renew','DockerGpu','Refund')"));
            lblTickets.Text = DataAccess.Scalar("SELECT COUNT(*) FROM SupportTickets WHERE Status='Open'").ToString();
            litRevenueChart.Text = BuildRevenueChart();
            gv.DataSource = DataAccess.Query("SELECT TOP 20 * FROM AuditLogs ORDER BY AuditId DESC");
            gv.DataBind();
        }

        /// <summary>
        /// Biểu đồ cột ngang CSS thuần: doanh thu 6 tháng từ Transactions.
        /// Doanh thu RÒNG = -SUM(Amount) của thuê/gia hạn/Docker GPU (Amount
        /// âm) cộng hoàn tiền hủy máy (Amount dương, tự trừ đi). Nạp ví
        /// không tính doanh thu. Bản cũ chỉ cộng dòng âm nên không trừ hoàn.
        /// Tháng không có giao dịch vẫn hiện cột 0 để trục thời gian liên tục.
        /// </summary>
        private string BuildRevenueChart()
        {
            var rows = DataAccess.Query(
                "SELECT YEAR(CreatedAt) AS Y, MONTH(CreatedAt) AS M, " +
                "ISNULL(-SUM(Amount),0) AS Revenue " +
                "FROM Transactions " +
                "WHERE Type IN ('Rent','Renew','DockerGpu','Refund') " +
                "AND CreatedAt >= DATEADD(MONTH, -5, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)) " +
                "GROUP BY YEAR(CreatedAt), MONTH(CreatedAt)");

            var revenueByMonth = new Dictionary<string, decimal>();
            foreach (System.Data.DataRow row in rows.Rows)
            {
                var key = Convert.ToInt32(row["Y"]) + "-" + Convert.ToInt32(row["M"]);
                revenueByMonth[key] = row["Revenue"] == DBNull.Value
                    ? 0m : Convert.ToDecimal(row["Revenue"]);
            }

            var firstMonth = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1).AddMonths(-5);
            var months = new List<DateTime>();
            var max = 0m;
            for (var i = 0; i < 6; i++)
            {
                var month = firstMonth.AddMonths(i);
                months.Add(month);
                decimal revenue;
                if (revenueByMonth.TryGetValue(month.Year + "-" + month.Month, out revenue) && revenue > max)
                    max = revenue;
            }

            var html = new StringBuilder();
            html.Append("<div class=\"chart\" role=\"img\" aria-label=\"Biểu đồ doanh thu 6 tháng gần nhất\">");
            foreach (var month in months)
            {
                decimal revenue;
                revenueByMonth.TryGetValue(month.Year + "-" + month.Month, out revenue);
                // Độ rộng cột theo % so với tháng cao nhất; tháng 0 vẫn để vạch mảnh cho dễ nhìn.
                var width = max > 0 && revenue > 0 ? Math.Max(1m, revenue * 100m / max) : 1m;
                var label = "Tháng " + month.Month + "/" + month.Year;
                html.Append("<div class=\"bar-row\">");
                html.Append("<span class=\"bar-label\">").Append(HttpUtility.HtmlEncode(label)).Append("</span>");
                html.Append("<span class=\"bar-track\"><span class=\"bar-fill\" style=\"width:")
                    .Append(width.ToString("0.0", CultureInfo.InvariantCulture))
                    .Append("%\"></span></span>");
                html.Append("<span class=\"bar-value\">")
                    .Append(HttpUtility.HtmlEncode(revenue.ToString("N0") + " đ"))
                    .Append("</span></div>");
            }
            html.Append("</div>");
            if (max == 0)
                html.Append("<p>Chưa có giao dịch thuê/gia hạn nào trong 6 tháng gần nhất.</p>");
            return html.ToString();
        }
    }
}
