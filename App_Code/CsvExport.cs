using System;
using System.Data;
using System.Globalization;
using System.Text;
using System.Web;

namespace CloudCampus
{
    /// <summary>
    /// Xuất CSV dùng chung (Admin/ExportCsv, Customer/Reports):
    /// quote chuẩn CSV + chống CSV injection + BOM UTF-8 cho Excel.
    /// </summary>
    public static class CsvExport
    {
        public static string BuildCsv(DataTable table)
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

        /// <summary>
        /// Gửi file CSV về trình duyệt. Response.End() kết thúc response
        /// (ném ThreadAbortException theo thiết kế ASP.NET) nên nơi gọi
        /// không đặt code nào sau lời gọi này.
        /// Tên file do server tạo cố định, không chứa input người dùng.
        /// </summary>
        public static void Download(string fileName, string csv)
        {
            var response = HttpContext.Current.Response;
            response.Clear();
            response.ClearHeaders();
            response.BufferOutput = true;
            response.ContentType = "text/csv; charset=utf-8";
            response.ContentEncoding = Encoding.UTF8;
            response.AddHeader("Content-Disposition",
                "attachment; filename=\"" + fileName + "\"");
            // BOM UTF-8 để Excel nhận diện đúng tiếng Việt.
            response.BinaryWrite(Encoding.UTF8.GetPreamble());
            response.Write(csv);
            response.Flush();
            response.End();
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
