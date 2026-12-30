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
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status IN ('Stopped','Suspended')) AS Stopped, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status='Suspended') AS Suspended, " +
                    "(SELECT COUNT(*) FROM VirtualMachines WHERE Status<>'Cancelled' " +
                    " AND ExpireAt >= GETDATE() AND ExpireAt < DATEADD(DAY, 7, GETDATE())) AS ExpiringSoon");
                var c = counts.Rows[0];

                lblRunning.Text = Convert.ToInt32(c["Running"]).ToString();
                lblStopped.Text = Convert.ToInt32(c["Stopped"]).ToString();

                var alerts = new DataTable();
                alerts.Columns.Add("Level", typeof(string));
                alerts.Columns.Add("Message", typeof(string));

                int activeCount;
            var view = BuildNodeView(nodes, alerts, out activeCount);
                lblNodes.Text = activeCount + "/" + nodes.Rows.Count;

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
    }
}
