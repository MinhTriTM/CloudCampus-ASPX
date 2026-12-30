using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace CloudCampus
{
    /// <summary>
    /// Truy cập dữ liệu duy nhất của hệ thống.
    /// Mọi câu lệnh đều dùng SqlParameter — tuyệt đối không nối chuỗi SQL
    /// với dữ liệu người dùng để chống SQL Injection.
    /// </summary>
    public static class DataAccess
    {
        private static string ConnectionString
        {
            get
            {
                // Docker/production: biến môi trường ghi đè Web.config.
                // Dev/IIS Express không đặt biến này thì dùng Web.config như cũ.
                var fromEnvironment = Environment.GetEnvironmentVariable("CLOUDCAMPUS_DB_CONNECTION");
                if (!string.IsNullOrWhiteSpace(fromEnvironment))
                    return fromEnvironment.Trim();
                return ConfigurationManager.ConnectionStrings["CloudCampusDb"].ConnectionString;
            }
        }

        public static SqlConnection CreateConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        public static DataTable Query(string sql, params SqlParameter[] parameters)
        {
            using (var conn = CreateConnection())
            using (var cmd = new SqlCommand(sql, conn))
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                using (var adapter = new SqlDataAdapter(cmd))
                {
                    var table = new DataTable();
                    adapter.Fill(table);
                    return table;
                }
            }
        }

        public static object Scalar(string sql, params SqlParameter[] parameters)
        {
            using (var conn = CreateConnection())
            using (var cmd = new SqlCommand(sql, conn))
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }

        public static int Execute(string sql, params SqlParameter[] parameters)
        {
            using (var conn = CreateConnection())
            using (var cmd = new SqlCommand(sql, conn))
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        public static SqlParameter Param(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }
    }
}
