using System;
using System.Data;
using System.Web.UI;

namespace CloudCampus
{
    /// <summary>
    /// Giám sát hệ thống cho Admin: mức dùng node, máy đang chạy và cảnh báo
    /// (node tạm ngưng, tài nguyên >= 85%, máy hết hạn trong 7 ngày,
    /// máy bị tạm ngưng). Chỉ Admin xem được — trang chứa email chủ máy.
    /// </summary>
    public partial class AdminMonitoring : Page
    {
        private const int HighLoadPercent = 85;

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack) Bind();
        }

        private void Bind()
        {
            lblCheckedAt.Text = DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss");
            try
            {
                var nodes = DataAccess.Query(
                    "SELECT NodeId, Name, Location, CpuTotal, CpuUsed, RamTotalGb, RamUsedGb, " +
                    "SsdTotalGb, SsdUsedGb, GpuTotal, GpuUsed, IsActive " +
                    "FROM Nodes ORDER BY IsActive DESC, NodeId");
                var counts = DataAccess.Query(
                    "SELECT " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status='Running') AS Running, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status='Stopped') AS OnlyStopped, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status IN ('Stopped','Suspended')) AS Stopped, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status='Suspended') AS Suspended, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status='Cancelled') AS Cancelled, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status<>'Cancelled' " +
                    " AND ExpireAt >= GETDATE() AND ExpireAt < DATEADD(DAY, 7, GETDATE())) AS ExpiringSoon");
                var c = counts.Rows[0];

                int runningCnt = Convert.ToInt32(c["Running"]);
                int onlyStoppedCnt = Convert.ToInt32(c["OnlyStopped"]);
                int suspendedCnt = Convert.ToInt32(c["Suspended"]);
                int cancelledCnt = Convert.ToInt32(c["Cancelled"]);

                lblRunning.Text = runningCnt.ToString();
                lblStopped.Text = Convert.ToInt32(c["Stopped"]).ToString();

                var alerts = new DataTable();
                alerts.Columns.Add("Level", typeof(string));
                alerts.Columns.Add("Message", typeof(string));

                int activeCount;
                var view = BuildNodeView(nodes, alerts, out activeCount);
                lblNodes.Text = activeCount + "/" + nodes.Rows.Count;

                litClusterGauges.Text = BuildClusterGauges(nodes);
                litVmDonut.Text = BuildVmDonut(runningCnt, onlyStoppedCnt, suspendedCnt, cancelledCnt);
                litNodeBars.Text = BuildNodeBars(nodes);

                var suspended = Convert.ToInt32(c["Suspended"]);
                if (suspended > 0)
                    alerts.Rows.Add("Trung bình",
                        suspended + " máy đang bị tạm ngưng (Suspended), thường do ví không đủ tiền gia hạn.");
                var expiring = Convert.ToInt32(c["ExpiringSoon"]);
                if (expiring > 0)
                    alerts.Rows.Add("Thấp",
                        expiring + " máy sẽ hết hạn trong 7 ngày tới; nhắc khách gia hạn hoặc sao lưu dữ liệu.");

                lblAlerts.Text = alerts.Rows.Count.ToString();
                lblNoAlert.Visible = alerts.Rows.Count == 0;
                gvAlerts.Visible = alerts.Rows.Count > 0;
                gvAlerts.DataSource = alerts;
                gvAlerts.DataBind();

                gvNodes.DataSource = view;
                gvNodes.DataBind();

                gvMachines.DataSource = DataAccess.Query(
                    "SELECT TOP 50 vm.VmId, p.Name AS PlanName, u.Email AS OwnerEmail, " +
                    "n.Name AS NodeName, vm.OsName, vm.IpAddress, vm.ExpireAt " +
                    "FROM VirtualMachines vm JOIN Plans p ON p.PlanId=vm.PlanId " +
                    "JOIN Users u ON u.UserId=vm.UserId JOIN Nodes n ON n.NodeId=vm.NodeId " +
                    "WHERE vm.Status='Running' ORDER BY vm.StartAt DESC, vm.VmId DESC");
                gvMachines.DataBind();

                pnlMain.Visible = true;
                lblMsg.Visible = false;
            }
            catch (Exception)
            {
                // Không lộ chi tiết lỗi database ra giao diện.
                pnlMain.Visible = false;
                lblMsg.Visible = true;
                lblMsg.CssClass = "msg-error";
                lblMsg.Text = "Chưa tải được số liệu giám sát. Hãy chạy script " +
                              "Database/CloudCampus.sql rồi tải lại trang.";
            }
        }

        /// <summary>
        /// Dựng bảng node + sinh cảnh báo tài nguyên. Chuỗi DB giữ nguyên để
        /// markup xuất bằng BoundField HtmlEncode / &lt;%#: %&gt;; class badge
        /// lấy từ whitelist theo trạng thái và ngưỡng tải.
        /// </summary>
        private static DataTable BuildNodeView(DataTable nodes, DataTable alerts,
                                               out int activeCount)
        {
            var view = new DataTable();
            view.Columns.Add("Name", typeof(string));
            view.Columns.Add("LocationText", typeof(string));
            view.Columns.Add("StatusClass", typeof(string));
            view.Columns.Add("StatusText", typeof(string));
            view.Columns.Add("CpuText", typeof(string));
            view.Columns.Add("RamText", typeof(string));
            view.Columns.Add("SsdText", typeof(string));
            view.Columns.Add("GpuText", typeof(string));
            view.Columns.Add("MaxPct", typeof(int));
            view.Columns.Add("LoadClass", typeof(string));

            activeCount = 0;
            foreach (DataRow n in nodes.Rows)
            {
                var name = Convert.ToString(n["Name"]);
                var isActive = Convert.ToBoolean(n["IsActive"]);
                if (isActive) activeCount++;
                else alerts.Rows.Add("Cao", "Node \"" + name + "\" đang tạm ngưng, không nhận máy mới.");

                var cpu = Percent(Convert.ToInt32(n["CpuUsed"]), Convert.ToInt32(n["CpuTotal"]));
                var ram = Percent(Convert.ToInt32(n["RamUsedGb"]), Convert.ToInt32(n["RamTotalGb"]));
                var ssd = Percent(Convert.ToInt32(n["SsdUsedGb"]), Convert.ToInt32(n["SsdTotalGb"]));
                var gpu = Percent(Convert.ToInt32(n["GpuUsed"]), Convert.ToInt32(n["GpuTotal"]));
                var max = Math.Max(Math.Max(cpu, ram), Math.Max(ssd, gpu));

                if (isActive && max >= HighLoadPercent)
                    alerts.Rows.Add("Cao",
                        "Node \"" + name + "\" dùng tới " + max + "% tài nguyên (ngưỡng " +
                        HighLoadPercent + "%): CPU " + cpu + "%, RAM " + ram +
                        "%, SSD " + ssd + "%, GPU " + gpu + "%.");

                var row = view.NewRow();
                row["Name"] = name;
                row["LocationText"] = n["Location"] == DBNull.Value ||
                                      Convert.ToString(n["Location"]).Length == 0
                    ? "chưa ghi vị trí"
                    : Convert.ToString(n["Location"]);
                row["StatusClass"] = isActive ? "active" : "inactive";
                row["StatusText"] = isActive ? "Đang hoạt động" : "Tạm ngưng";
                row["CpuText"] = UsageText(Convert.ToInt32(n["CpuUsed"]),
                                           Convert.ToInt32(n["CpuTotal"]), "core", cpu);
                row["RamText"] = UsageText(Convert.ToInt32(n["RamUsedGb"]),
                                           Convert.ToInt32(n["RamTotalGb"]), "GB", ram);
                row["SsdText"] = UsageText(Convert.ToInt32(n["SsdUsedGb"]),
                                           Convert.ToInt32(n["SsdTotalGb"]), "GB", ssd);
                row["GpuText"] = UsageText(Convert.ToInt32(n["GpuUsed"]),
                                           Convert.ToInt32(n["GpuTotal"]), "GPU", gpu);
                row["MaxPct"] = max;
                row["LoadClass"] = max >= HighLoadPercent ? "cancelled"
                                 : max >= 70 ? "suspended" : "running";
                view.Rows.Add(row);
            }
            return view;
        }

        private static int Percent(int used, int total)
        {
            if (total <= 0) return 0;
            var pct = (int)Math.Round(used * 100.0 / total);
            return Math.Max(0, Math.Min(100, pct));
        }

        private static string UsageText(int used, int total, string unit, int pct)
        {
            return total <= 0 ? "không có " + unit
                              : used + "/" + total + " " + unit + " (" + pct + "%)";
        }

        private static string GaugeColor(int pct)
        {
            return pct >= HighLoadPercent ? "#ef4444" : pct >= 70 ? "#f59e0b" : "#0284c7";
        }

        private static string BuildClusterGauges(DataTable nodes)
        {
            int cpuU = 0, cpuT = 0, ramU = 0, ramT = 0, ssdU = 0, ssdT = 0, gpuU = 0, gpuT = 0;
            foreach (DataRow n in nodes.Rows)
            {
                if (!Convert.ToBoolean(n["IsActive"])) continue;
                cpuU += Convert.ToInt32(n["CpuUsed"]); cpuT += Convert.ToInt32(n["CpuTotal"]);
                ramU += Convert.ToInt32(n["RamUsedGb"]); ramT += Convert.ToInt32(n["RamTotalGb"]);
                ssdU += Convert.ToInt32(n["SsdUsedGb"]); ssdT += Convert.ToInt32(n["SsdTotalGb"]);
                gpuU += Convert.ToInt32(n["GpuUsed"]); gpuT += Convert.ToInt32(n["GpuTotal"]);
            }
            var items = new[]
            {
                new { Label = "CPU", Used = cpuU, Total = cpuT, Unit = "core", Color = "#0284c7" },
                new { Label = "RAM", Used = ramU, Total = ramT, Unit = "GB", Color = "#10b981" },
                new { Label = "SSD", Used = ssdU, Total = ssdT, Unit = "GB", Color = "#6366f1" },
                new { Label = "GPU", Used = gpuU, Total = gpuT, Unit = "GPU", Color = "#8b5cf6" }
            };
            var ci = System.Globalization.CultureInfo.InvariantCulture;
            const double r = 34, circ = 2 * Math.PI * r;
            var sb = new System.Text.StringBuilder("<div class=\"mon-gauges-grid\">");
            foreach (var it in items)
            {
                int pct = Percent(it.Used, it.Total);
                double dash = circ * pct / 100.0;
                string col = pct >= HighLoadPercent ? "#ef4444" : pct >= 70 ? "#f59e0b" : it.Color;
                sb.Append("<div class=\"mon-gauge\">");
                sb.Append("<svg viewBox=\"0 0 88 88\" class=\"mon-gauge-svg\" aria-hidden=\"true\">");
                sb.AppendFormat(ci, "<circle cx=\"44\" cy=\"44\" r=\"{0:0.#}\" class=\"mon-gauge-bg\" />", r);
                sb.AppendFormat(ci, "<circle cx=\"44\" cy=\"44\" r=\"{0:0.#}\" class=\"mon-gauge-fg\" stroke=\"{1}\" stroke-dasharray=\"{2:0.##} {3:0.##}\" transform=\"rotate(-90 44 44)\" />", r, col, dash, circ);
                sb.AppendFormat(ci, "<text x=\"44\" y=\"48\" text-anchor=\"middle\" class=\"mon-gauge-pct\">{0}%</text>", pct);
                sb.Append("</svg>");
                sb.Append("<div class=\"mon-gauge-meta\">");
                sb.Append("<strong>").Append(it.Label).Append("</strong>");
                sb.Append("<span>").Append(it.Total > 0 ? it.Used + " / " + it.Total + " " + it.Unit : "0 " + it.Unit).Append("</span>");
                sb.Append("</div></div>");
            }
            sb.Append("</div>");
            return sb.ToString();
        }

        private static string BuildVmDonut(int running, int stopped, int suspended, int cancelled)
        {
            int total = running + stopped + suspended + cancelled;
            var segs = new[]
            {
                new { Name = "Running", Count = running, Color = "#10b981" },
                new { Name = "Stopped", Count = stopped, Color = "#94a3b8" },
                new { Name = "Suspended", Count = suspended, Color = "#f59e0b" },
                new { Name = "Cancelled", Count = cancelled, Color = "#ef4444" }
            };
            var ci = System.Globalization.CultureInfo.InvariantCulture;
            const double r = 52, circ = 2 * Math.PI * r;
            var sb = new System.Text.StringBuilder("<div class=\"mon-donut-wrap\">");
            sb.Append("<svg viewBox=\"0 0 140 140\" class=\"mon-donut-svg\" role=\"img\" aria-label=\"Phân bổ trạng thái máy ảo\">");
            sb.AppendFormat(ci, "<circle cx=\"70\" cy=\"70\" r=\"{0:0.#}\" class=\"mon-donut-bg\" />", r);
            if (total > 0)
            {
                double offset = 0;
                foreach (var s in segs)
                {
                    if (s.Count <= 0) continue;
                    double len = circ * s.Count / total;
                    sb.AppendFormat(ci,
                        "<circle cx=\"70\" cy=\"70\" r=\"{0:0.#}\" fill=\"none\" stroke=\"{1}\" stroke-width=\"16\" stroke-dasharray=\"{2:0.##} {3:0.##}\" stroke-dashoffset=\"{4:0.##}\" transform=\"rotate(-90 70 70)\"><title>{5}: {6} máy</title></circle>",
                        r, s.Color, len, circ, -offset, s.Name, s.Count);
                    offset += len;
                }
            }
            sb.AppendFormat(ci, "<text x=\"70\" y=\"68\" text-anchor=\"middle\" class=\"mon-donut-num\">{0}</text>", total);
            sb.Append("<text x=\"70\" y=\"85\" text-anchor=\"middle\" class=\"mon-donut-sub\">máy ảo</text>");
            sb.Append("</svg><div class=\"mon-legend\">");
            foreach (var s in segs)
            {
                int pct = total > 0 ? (int)Math.Round(s.Count * 100.0 / total) : 0;
                sb.Append("<div class=\"mon-legend-row\">");
                sb.AppendFormat("<span class=\"mon-lg-left\"><i style=\"background:{0}\"></i>{1}</span>", s.Color, s.Name);
                sb.AppendFormat("<strong>{0} <small>({1}%)</small></strong></div>", s.Count, pct);
            }
            sb.Append("</div></div>");
            return sb.ToString();
        }

        private static string BuildNodeBars(DataTable nodes)
        {
            if (nodes.Rows.Count == 0)
                return "<div class=\"md-chart-empty\">Chưa có node nào.</div>";

            var sb = new System.Text.StringBuilder("<div class=\"mon-node-bars\">");
            foreach (DataRow n in nodes.Rows)
            {
                string name = System.Web.HttpUtility.HtmlEncode(Convert.ToString(n["Name"]));
                bool active = Convert.ToBoolean(n["IsActive"]);
                int cpu = Percent(Convert.ToInt32(n["CpuUsed"]), Convert.ToInt32(n["CpuTotal"]));
                int ram = Percent(Convert.ToInt32(n["RamUsedGb"]), Convert.ToInt32(n["RamTotalGb"]));
                int ssd = Percent(Convert.ToInt32(n["SsdUsedGb"]), Convert.ToInt32(n["SsdTotalGb"]));
                int gpu = Percent(Convert.ToInt32(n["GpuUsed"]), Convert.ToInt32(n["GpuTotal"]));

                sb.Append("<div class=\"mon-nb-item\">");
                sb.Append("<div class=\"mon-nb-head\"><strong>").Append(name).Append("</strong>");
                sb.Append(active ? "<span class=\"badge running\">Online</span>" : "<span class=\"badge stopped\">Tạm ngưng</span>");
                sb.Append("</div>");
                AppendMiniBar(sb, "CPU", cpu);
                AppendMiniBar(sb, "RAM", ram);
                AppendMiniBar(sb, "SSD", ssd);
                if (Convert.ToInt32(n["GpuTotal"]) > 0) AppendMiniBar(sb, "GPU", gpu);
                sb.Append("</div>");
            }
            sb.Append("</div>");
            return sb.ToString();
        }

        private static void AppendMiniBar(System.Text.StringBuilder sb, string label, int pct)
        {
            string col = GaugeColor(pct);
            sb.Append("<div class=\"mon-mb-row\">");
            sb.Append("<span class=\"mon-mb-lbl\">").Append(label).Append("</span>");
            sb.Append("<div class=\"mon-mb-track\"><div class=\"mon-mb-fill\" style=\"width:").Append(pct).Append("%;background:").Append(col).Append("\"></div></div>");
            sb.Append("<span class=\"mon-mb-val\">").Append(pct).Append("%</span></div>");
        }
    }
}
