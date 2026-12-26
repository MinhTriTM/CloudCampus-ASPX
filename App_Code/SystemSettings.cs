using System;
using System.Globalization;

namespace CloudCampus
{
    /// <summary>
    /// Cài đặt hệ thống mô phỏng lưu ở bảng Settings([Key], [Value]),
    /// Admin sửa tại Admin/SystemSettings.aspx.
    /// Đọc (Get*) là fail-safe: database cũ chưa có bảng Settings hoặc
    /// lỗi kết nối thì trả giá trị mặc định, trang công khai không sập.
    /// Ghi (Set) ném exception để trang Admin báo rõ cần chạy migration.
    /// </summary>
    public static class SystemSettings
    {
        public const string MaintenanceMode = "maintenance_mode";
        public const string MaintenanceMessage = "maintenance_message";
        public const string TermDiscount3M = "term_discount_3m";
        public const string TermDiscount6M = "term_discount_6m";
        public const string TermDiscount12M = "term_discount_12m";
        public const string ReferralReward = "referral_reward";

        public const string DefaultMaintenanceMessage =
            "Hệ thống đang bảo trì theo kế hoạch. Máy ảo hiện tại vẫn hoạt động; " +
            "vui lòng quay lại sau ít phút.";

        public static string Get(string key, string defaultValue)
        {
            try
            {
                var v = DataAccess.Scalar(
                    "SELECT [Value] FROM Settings WHERE [Key]=@key",
                    DataAccess.Param("@key", key));
                if (v == null || v == DBNull.Value) return defaultValue;
                var text = Convert.ToString(v);
                return string.IsNullOrWhiteSpace(text) ? defaultValue : text;
            }
            catch
            {
                // Bảng Settings chưa có (DB cũ) hoặc DB chưa sẵn sàng:
                // dùng mặc định thay vì làm sập trang đang đọc cài đặt.
                return defaultValue;
            }
        }

        public static bool GetBool(string key, bool defaultValue)
        {
            var text = Get(key, defaultValue ? "1" : "0").Trim();
            if (text == "1" || string.Equals(text, "true", StringComparison.OrdinalIgnoreCase))
                return true;
            if (text == "0" || string.Equals(text, "false", StringComparison.OrdinalIgnoreCase))
                return false;
            return defaultValue;
        }

        public static int GetInt(string key, int defaultValue)
        {
            int value;
            return int.TryParse(Get(key, defaultValue.ToString(CultureInfo.InvariantCulture)),
                       NumberStyles.Integer, CultureInfo.InvariantCulture, out value)
                ? value
                : defaultValue;
        }

        public static decimal GetDecimal(string key, decimal defaultValue)
        {
            decimal value;
            return decimal.TryParse(Get(key, defaultValue.ToString(CultureInfo.InvariantCulture)),
                       NumberStyles.Number, CultureInfo.InvariantCulture, out value)
                ? value
                : defaultValue;
        }

        /// <summary>Bảng Settings tồn tại và đọc được hay không (trang Admin kiểm tra trước khi cho lưu).</summary>
        public static bool IsAvailable()
        {
            try
            {
                var v = DataAccess.Scalar("SELECT OBJECT_ID('Settings')");
                return v != null && v != DBNull.Value;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>Upsert một khóa. Ném exception nếu bảng chưa có để nơi gọi báo migration.</summary>
        public static void Set(string key, string value)
        {
            DataAccess.Execute(
                "MERGE Settings AS target " +
                "USING (SELECT @key AS [Key]) AS source ON target.[Key] = source.[Key] " +
                "WHEN MATCHED THEN UPDATE SET [Value]=@value " +
                "WHEN NOT MATCHED THEN INSERT ([Key], [Value]) VALUES (@key, @value);",
                DataAccess.Param("@key", key),
                DataAccess.Param("@value", value ?? string.Empty));
        }
    }
}
