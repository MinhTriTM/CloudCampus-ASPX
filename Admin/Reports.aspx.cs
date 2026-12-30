using System;
using System.Data;
using System.Globalization;
using System.Text;
using System.Web;
using System.Web.UI;

namespace CloudCampus
{
    public partial class AdminReports : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack) Bind();
        }

        protected void Filter_Changed(object sender, EventArgs e)
        {
            Bind();
        }

        private DataTable QueryRevenue(string period)
        {
            if (period == "year")
            {
                return DataAccess.Query(
                    "SELECT CAST(YEAR(CreatedAt) AS VARCHAR(4)) AS Period, " +
                    "SUM(CASE WHEN Type<>'Refund' THEN 1 ELSE 0 END) AS Orders, " +
                    "ISNULL(-SUM(Amount),0) AS Revenue " +
                    "FROM Transactions WHERE Type IN ('Rent','Renew','DockerGpu','Refund') " +
                    "GROUP BY YEAR(CreatedAt) ORDER BY YEAR(CreatedAt) ASC");
            }
            return DataAccess.Query(
                "SELECT CAST(YEAR(CreatedAt) AS VARCHAR(4)) + '-' + RIGHT('0' + CAST(MONTH(CreatedAt) AS VARCHAR(2)), 2) AS Period, " +
                "SUM(CASE WHEN Type<>'Refund' THEN 1 ELSE 0 END) AS Orders, " +
                "ISNULL(-SUM(Amount),0) AS Revenue " +
                "FROM Transactions WHERE Type IN ('Rent','Renew','DockerGpu','Refund') " +
                "GROUP BY YEAR(CreatedAt), MONTH(CreatedAt) ORDER BY YEAR(CreatedAt) ASC, MONTH(CreatedAt) ASC");
        }

        private void Bind()
        {
            bool byYear = ddlPeriod.SelectedValue == "year";
            bool showChart = ddlView.SelectedValue == "chart";

            DataTable dt = QueryRevenue(ddlPeriod.SelectedValue);
            decimal totalRev = 0m;
            int totalOrders = 0;
            foreach (DataRow r in dt.Rows)
            {
                totalRev += Convert.ToDecimal(r["Revenue"]);
                totalOrders += Convert.ToInt32(r["Orders"]);
            }
            decimal avgRev = dt.Rows.Count > 0 ? Math.Round(totalRev / dt.Rows.Count, 0) : 0m;

            lblSumRevenue.Text = totalRev.ToString("N0") + " đ";
            lblSumOrders.Text = totalOrders.ToString("N0");
            lblAvgLabel.Text = byYear ? "Trung bình / năm" : "Trung bình / tháng";
            lblAvgRevenue.Text = avgRev.ToString("N0") + " đ";

            string title = byYear ? "Doanh thu theo năm" : "Doanh thu theo tháng";
            lblChartTitle.Text = title;
            lblTableTitle.Text = title + " (bảng Excel)";

            pnlChart.Visible = showChart;
            pnlExcel.Visible = !showChart;

            if (showChart)
            {
                litRevenueChart.Text = BuildBarChartSvg(dt);
            }
            else
            {
                // Bảng Excel hiển thị mới nhất lên đầu
                DataView dv = dt.DefaultView;
                dv.Sort = "Period DESC";
                gvRevenue.DataSource = dv;
                gvRevenue.DataBind();
            }

            gvPlan.DataSource = DataAccess.Query(
                "SELECT p.Name, COUNT(*) AS Rentals FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                "GROUP BY p.Name ORDER BY Rentals DESC");
            gvPlan.DataBind();
            gvNode.DataSource = DataAccess.Query("SELECT * FROM Nodes ORDER BY NodeId");
            gvNode.DataBind();
        }

        private static string BuildBarChartSvg(DataTable dt)
        {
            if (dt.Rows.Count == 0)
                return "<div class=\"md-chart-empty\">Chưa có dữ liệu doanh thu.</div>";

            decimal maxVal = 0m;
            foreach (DataRow r in dt.Rows)
            {
                decimal v = Convert.ToDecimal(r["Revenue"]);
                if (v > maxVal) maxVal = v;
            }
            if (maxVal <= 0m) maxVal = 1m;

            int n = dt.Rows.Count;
            const double w = 780, h = 270, padL = 74, padR = 24, padT = 32, padB = 42;
            double plotW = w - padL - padR;
            double plotH = h - padT - padB;
            double step = plotW / n;
            double barW = Math.Min(64, Math.Max(18, step * 0.56));
            var ci = CultureInfo.InvariantCulture;

            var sb = new StringBuilder();
            sb.Append("<div class=\"md-chart-wrap\">");
            sb.Append("<svg viewBox=\"0 0 780 270\" class=\"rpt-bar-svg\" role=\"img\" aria-label=\"Biểu đồ cột doanh thu\">");
            sb.Append("<defs><linearGradient id=\"rptBarGrad\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\">");
            sb.Append("<stop offset=\"0%\" stop-color=\"#3D60BF\"/><stop offset=\"100%\" stop-color=\"#0EA5E9\"/>");
            sb.Append("</linearGradient></defs>");

            for (int t = 0; t <= 4; t++)
            {
                double frac = t / 4.0;
                double y = padT + plotH * (1.0 - frac);
                decimal tickVal = Math.Round(maxVal * (decimal)frac, 0);
                sb.AppendFormat(ci, "<line x1=\"{0:0.#}\" y1=\"{1:0.#}\" x2=\"{2:0.#}\" y2=\"{1:0.#}\" class=\"md-grid-line\" />", padL, y, w - padR);
                sb.AppendFormat(ci, "<text x=\"{0:0.#}\" y=\"{1:0.#}\" text-anchor=\"end\" class=\"md-axis-lbl\">{2}</text>",
                    padL - 8, y + 4, FormatShortMoney(tickVal));
            }

            for (int i = 0; i < n; i++)
            {
                var r = dt.Rows[i];
                string period = Convert.ToString(r["Period"]);
                decimal rev = Convert.ToDecimal(r["Revenue"]);
                int orders = Convert.ToInt32(r["Orders"]);
                double bh = Math.Max(rev > 0 ? 4 : 1, (double)(Math.Max(0, rev) / maxVal) * plotH);
                double x = padL + step * i + (step - barW) / 2.0;
                double y = padT + plotH - bh;
                double cx = x + barW / 2.0;

                sb.AppendFormat(ci,
                    "<rect x=\"{0:0.#}\" y=\"{1:0.#}\" width=\"{2:0.#}\" height=\"{3:0.#}\" rx=\"7\" fill=\"url(#rptBarGrad)\" class=\"rpt-bar\"><title>{4}: {5:N0} đ ({6} đơn)</title></rect>",
                    x, y, barW, bh, HttpUtility.HtmlAttributeEncode(period), rev, orders);
                sb.AppendFormat(ci,
                    "<text x=\"{0:0.#}\" y=\"{1:0.#}\" text-anchor=\"middle\" class=\"rpt-val-lbl\">{2}</text>",
                    cx, y - 7, FormatShortMoney(rev));
                sb.AppendFormat(ci,
                    "<text x=\"{0:0.#}\" y=\"{1:0.#}\" text-anchor=\"middle\" class=\"md-axis-lbl\">{2}</text>",
                    cx, h - 16, HttpUtility.HtmlEncode(period));
            }

            sb.Append("</svg></div>");
            return sb.ToString();
        }

        private static string FormatShortMoney(decimal val)
        {
            if (Math.Abs(val) >= 1000000000m) return (val / 1000000000m).ToString("0.#") + "T";
            if (Math.Abs(val) >= 1000000m) return (val / 1000000m).ToString("0.#") + "M";
            if (Math.Abs(val) >= 1000m) return (val / 1000m).ToString("0.#") + "K";
            return val.ToString("0");
        }

        protected void btnExportCsv_Click(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            string period = ddlPeriod.SelectedValue == "year" ? "year" : "month";
            DataTable dt = QueryRevenue(period);
            string csv = CsvExport.BuildCsv(dt);
            AuditLog.Write("ExportCsv", "Reports period=" + period + "; Rows=" + dt.Rows.Count);
            string fileName = "cloudcampus-revenue-" + period + "-" +
                DateTime.Now.ToString("yyyyMMdd", CultureInfo.InvariantCulture) + ".csv";
            CsvExport.Download(fileName, csv);
        }
    }
}
