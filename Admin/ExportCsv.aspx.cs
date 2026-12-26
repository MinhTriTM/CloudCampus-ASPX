using System;
using System.Data;
using System.Globalization;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    /// <summary>
    /// Xuất CSV cho quản trị viên: doanh thu theo tháng, giao dịch, người dùng.
    /// Xuất bằng nút postback với CommandArgument thuộc whitelist cố định;
    /// SQL là chuỗi tĩnh theo từng loại, không nối dữ liệu người dùng vào SQL.
    /// </summary>
    public partial class AdminExportCsv : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
        }

        protected void btnExport_Command(object sender, CommandEventArgs e)
        {
            // Kiểm tra quyền lại ngay trước khi xuất, không chỉ dựa vào Page_Load.
            AuthHelper.RequireRole(Roles.Admin);

            string type = e.CommandArgument as string;
            string sql;
            string filePrefix;
            switch (type)
            {
                case "revenue":
                    sql = "SELECT FORMAT(CreatedAt,'yyyy-MM') AS Month, COUNT(*) AS Orders, " +
                          "SUM(Amount) AS Revenue FROM Invoices WHERE Status='Paid' " +
                          "GROUP BY FORMAT(CreatedAt,'yyyy-MM') ORDER BY Month DESC";
                    filePrefix = "cloudcampus-revenue";
                    break;
                case "transactions":
                    sql = "SELECT TOP (5000) t.TransactionId, u.Email, t.Type, t.Amount, " +
                          "t.Note, t.CreatedAt FROM Transactions t " +
                          "JOIN Users u ON u.UserId = t.UserId " +
                          "ORDER BY t.CreatedAt DESC, t.TransactionId DESC";
                    filePrefix = "cloudcampus-transactions";
                    break;
                case "users":
                    // Chỉ chọn các cột liệt kê rõ ràng; không lấy cột mật khẩu/mã băm.
                    sql = "SELECT u.UserId, u.Email, u.FullName, u.Phone, r.Name AS Role, " +
                          "u.IsActive, ISNULL(w.Balance, 0) AS Balance, u.CreatedAt " +
                          "FROM Users u JOIN Roles r ON r.RoleId = u.RoleId " +
                          "LEFT JOIN Wallets w ON w.UserId = u.UserId ORDER BY u.UserId";
                    filePrefix = "cloudcampus-users";
                    break;
                default:
                    // Ngoài whitelist: không xuất gì cả.
                    return;
            }

            DataTable table = DataAccess.Query(sql);
            string csv = BuildCsv(table);

            AuditLog.Write("ExportCsv",
                "Type=" + type + "; Rows=" + table.Rows.Count.ToString(CultureInfo.InvariantCulture));

            string fileName = filePrefix + "-" +
                DateTime.Now.ToString("yyyyMMdd", CultureInfo.InvariantCulture) + ".csv";

            Response.Clear();
            Response.ClearHeaders();
            Response.BufferOutput = true;
            Response.ContentType = "text/csv; charset=utf-8";
            Response.ContentEncoding = Encoding.UTF8;
            Response.AddHeader("Content-Disposition",
                "attachment; filename=\"" + fileName + "\"");
            // BOM UTF-8 để Excel nhận diện đúng tiếng Việt.
            Response.BinaryWrite(Encoding.UTF8.GetPreamble());
            Response.Write(csv);
            Response.Flush();
            // End là câu lệnh cuối: nó kết thúc response tại đây (ném ThreadAbortException
            // theo thiết kế của ASP.NET) nên không đặt code nào sau nó.
            Response.End();
        }

        private static string BuildCsv(DataTable table)
        {
            var sb = new StringBuilder();

            for (int i = 0; i < table.Columns.Count; i++)
            {
                if (i > 0) sb.Append(',');
                sb.Append(EscapeCsv(table.Columns[i].ColumnName, true));
            }
            sb.Append("\r\n");

            foreach (DataRow row in table.Rows)
            {
                for (int i = 0; i < table.Columns.Count; i++)
                {
                    if (i > 0) sb.Append(',');
                    sb.Append(FormatCell(row[i]));
                }
                sb.Append("\r\n");
            }
            return sb.ToString();
        }

        /// <summary>Định dạng một ô theo culture invariant để Excel/máy khác đọc ổn định.</summary>
        private static string FormatCell(object value)
        {
            if (value == null || value == DBNull.Value) return string.Empty;

            // Ô chữ: phải qua chống CSV injection.
            string text = value as string;
            if (text != null) return EscapeCsv(text, true);

            // Ô có kiểu rõ ràng (số/ngày/bool) do server định dạng nên không thể
            // chứa công thức; giữ nguyên số âm thay vì biến thành chữ.
            if (value is DateTime)
                return EscapeCsv(((DateTime)value).ToString(
                    "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture), false);
            if (value is decimal)
                return EscapeCsv(((decimal)value).ToString(
                    "0.##", CultureInfo.InvariantCulture), false);
            if (value is double)
                return EscapeCsv(((double)value).ToString(
                    "0.##", CultureInfo.InvariantCulture), false);
            if (value is float)
                return EscapeCsv(((float)value).ToString(
                    "0.##", CultureInfo.InvariantCulture), false);
            if (value is bool)
                return EscapeCsv((bool)value ? "True" : "False", false);

            return EscapeCsv(Convert.ToString(value, CultureInfo.InvariantCulture), false);
        }

        /// <summary>
        /// Chống CSV injection + quote chuẩn CSV.
        /// Ô chữ bắt đầu (sau khi bỏ khoảng trắng đầu) bằng = + - @ được tiền tố
        /// dấu nháy đơn để Excel/Sheets hiểu là chữ, không chạy công thức.
        /// Ô chứa dấu phẩy, dấu ngoặc kép hoặc xuống dòng được bọc ngoặc kép,
        /// ngoặc kép bên trong nhân đôi.
        /// </summary>
        private static string EscapeCsv(string value, bool isText)
        {
            if (string.IsNullOrEmpty(value)) return string.Empty;

            if (isText)
            {
                string trimmed = value.TrimStart(' ', '\t', '\r', '\n');
                if (trimmed.Length > 0 &&
                    (trimmed[0] == '=' || trimmed[0] == '+' ||
                     trimmed[0] == '-' || trimmed[0] == '@'))
                {
                    value = "'" + trimmed;
                }
            }

            bool needsQuote = value.IndexOfAny(new[] { ',', '"', '\r', '\n' }) >= 0
                              || value != value.Trim();
            if (!needsQuote) return value;
            return "\"" + value.Replace("\"", "\"\"") + "\"";
        }
    }
}
