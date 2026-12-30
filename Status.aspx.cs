using System;
using System.Data;
using System.Globalization;
using System.Web.UI;

namespace CloudCampus
{
    /// <summary>
    /// Trang trạng thái công khai (không cần đăng nhập): mức dùng tài nguyên
    /// từng node + tổng máy đang Running. Uptime là MÔ PHỎNG deterministic
    /// suy ra từ NodeId/IsActive, không phải số đo thật.
    /// </summary>
    public partial class SystemStatus : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Trang công khai: cố ý KHÔNG gọi AuthHelper.RequireRole.
            if (!IsPostBack) Bind();
        }

        private void Bind()
        {
            lblCheckedAt.Text = DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss");

            // Banner bảo trì từ cài đặt hệ thống (Admin/SystemSettings.aspx).
            // SystemSettings.Get* fail-safe: DB cũ chưa có bảng Settings thì
            // coi như không bảo trì, trang công khai vẫn mở bình thường.
            // Bảo trì ở bản demo chỉ hiện banner, không khóa đăng nhập/thuê máy.
            if (SystemSettings.GetBool(SystemSettings.MaintenanceMode, false))
            {
                pnlMaintenance.Visible = true;
                lblMaintenanceMessage.Text = System.Web.HttpUtility.HtmlEncode(
                    SystemSettings.Get(SystemSettings.MaintenanceMessage,
                        SystemSettings.DefaultMaintenanceMessage));
            }
            try
            {
                var nodes = DataAccess.Query(
                    "SELECT NodeId, Name, Location, CpuTotal, CpuUsed, RamTotalGb, RamUsedGb, " +
                    "SsdTotalGb, SsdUsedGb, GpuTotal, GpuUsed, IsActive " +
                    "FROM Nodes ORDER BY IsActive DESC, NodeId");
                var running = DataAccess.Scalar(
                    "SELECT COUNT(*) FROM VirtualMachines WHERE Status='Running'");

                lblRunningMachines.Text =
                    (running == null || running == DBNull.Value ? 0 : Convert.ToInt32(running)).ToString();

                int activeCount;
                var view = BuildView(nodes, out activeCount);
                lblActiveNodes.Text = activeCount.ToString();
                lblTotalNodes.Text = nodes.Rows.Count.ToString();
                lblEmpty.Visible = nodes.Rows.Count == 0;
                rptNodes.DataSource = view;
                rptNodes.DataBind();
                pnlStatus.Visible = true;
                lblMsg.Visible = false;
            }
            catch (Exception)
            {
                // CSDL chưa sẵn sàng: trang công khai vẫn mở, chỉ báo chưa tải được
                // (cùng cách xử lý với Compare.aspx; không lộ chi tiết lỗi ra ngoài).
                pnlStatus.Visible = false;
                lblMsg.Text = "Chưa tải được trạng thái hệ thống. Hãy chạy script " +
                              "Database/CloudCampus.sql rồi tải lại trang.";
                lblMsg.Visible = true;
            }
        }

        /// <summary>
        /// Dựng bảng hiển thị: mọi chuỗi DB (Name, Location) giữ nguyên để markup
        /// xuất bằng &lt;%#: %&gt; (HtmlEncode), class badge lấy từ whitelist,
        /// phần trăm là số nguyên đã kẹp 0–100 nên đưa vào style width an toàn.
        /// </summary>
        private static DataTable BuildView(DataTable nodes, out int activeCount)
        {
            var view = new DataTable();
            view.Columns.Add("Name", typeof(string));
            view.Columns.Add("LocationText", typeof(string));
            view.Columns.Add("StatusClass", typeof(string));
            view.Columns.Add("StatusText", typeof(string));
            view.Columns.Add("UptimeSim", typeof(string));
            view.Columns.Add("CpuPct", typeof(int));
            view.Columns.Add("CpuText", typeof(string));
            view.Columns.Add("RamPct", typeof(int));
            view.Columns.Add("RamText", typeof(string));
            view.Columns.Add("SsdPct", typeof(int));
            view.Columns.Add("SsdText", typeof(string));
            view.Columns.Add("GpuPct", typeof(int));
            view.Columns.Add("GpuText", typeof(string));

            activeCount = 0;
            foreach (DataRow n in nodes.Rows)
            {
                var nodeId = Convert.ToInt32(n["NodeId"]);
                var isActive = Convert.ToBoolean(n["IsActive"]);
                if (isActive) activeCount++;

                var row = view.NewRow();
                row["Name"] = Convert.ToString(n["Name"]);
                row["LocationText"] = n["Location"] == DBNull.Value ||
                                      Convert.ToString(n["Location"]).Length == 0
                    ? "chưa ghi vị trí"
                    : Convert.ToString(n["Location"]);
                // Whitelist class badge, không đưa thẳng dữ liệu DB vào thuộc tính class.
                row["StatusClass"] = isActive ? "active" : "inactive";
                row["StatusText"] = isActive ? "Đang hoạt động" : "Tạm ngưng";
                row["UptimeSim"] = SimulatedUptime(nodeId, isActive);

                FillUsage(row, "Cpu", Convert.ToInt32(n["CpuUsed"]),
                    Convert.ToInt32(n["CpuTotal"]), "core");
                FillUsage(row, "Ram", Convert.ToInt32(n["RamUsedGb"]),
                    Convert.ToInt32(n["RamTotalGb"]), "GB");
                FillUsage(row, "Ssd", Convert.ToInt32(n["SsdUsedGb"]),
                    Convert.ToInt32(n["SsdTotalGb"]), "GB");
                FillUsage(row, "Gpu", Convert.ToInt32(n["GpuUsed"]),
                    Convert.ToInt32(n["GpuTotal"]), "GPU");
                view.Rows.Add(row);
            }
            return view;
        }

        private static void FillUsage(DataRow row, string prefix, int used, int total, string unit)
        {
            var pct = total <= 0 ? 0 : (int)Math.Round(used * 100.0 / total);
            row[prefix + "Pct"] = Math.Max(0, Math.Min(100, pct));
            row[prefix + "Text"] = total <= 0
                ? "không có " + unit
                : used + "/" + total + " " + unit + " (" + pct + "%)";
        }

        /// <summary>
        /// Uptime MÔ PHỎNG: suy ra deterministic từ NodeId (cùng node luôn ra cùng số,
        /// không dùng Random, không giả danh số đo thật). Node tạm ngưng thì không có uptime.
        /// </summary>
        private static string SimulatedUptime(int nodeId, bool isActive)
        {
            if (!isActive) return "— (node đang tạm ngưng)";
            var days = 7 + (nodeId * 37) % 83;          // 7–89 ngày
            var hours = (nodeId * 13) % 24;             // 0–23 giờ
            var percent = 99.0 + ((nodeId * 7) % 9) / 10.0; // 99,0–99,8%
            return "~" + days + " ngày " + hours + " giờ (" +
                   percent.ToString("0.0", CultureInfo.InvariantCulture) +
                   "%) — mô phỏng, không phải đo thật";
        }
    }
}
