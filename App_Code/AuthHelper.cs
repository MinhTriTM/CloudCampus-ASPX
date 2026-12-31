using System;
using System.Web;

namespace CloudCampus
{
    public static class Roles
    {
        public const string Admin = "Admin";
        public const string Technician = "Technician";
        public const string Customer = "Customer";
    }

    /// <summary>
    /// Phân quyền kiểm tra ở server cho từng trang.
    /// Ẩn menu chỉ là giao diện; RequireRole mới là chốt chặn thật.
    /// </summary>
    public static class AuthHelper
    {
        public static int? CurrentUserId
        {
            get
            {
                var v = HttpContext.Current.Session["UserId"];
                return v == null ? (int?)null : Convert.ToInt32(v);
            }
        }

        public static string CurrentRole
        {
            get { return HttpContext.Current.Session["Role"] as string; }
        }

        public static string CurrentUserName
        {
            get { return HttpContext.Current.Session["UserName"] as string; }
        }

        public static bool IsLoggedIn { get { return CurrentUserId.HasValue; } }

        public static void SignIn(int userId, string userName, string role)
        {
            var session = HttpContext.Current.Session;
            session.Clear();
            session["UserId"] = userId;
            session["UserName"] = userName;
            session["Role"] = role;
        }

        public static void SignOut()
        {
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }

        /// <summary>Gọi ở Page_Load của mọi trang cần quyền. Sai quyền thì chuyển hướng.
        /// Kiểm lại IsActive + Role ở DB mỗi request (#24): tài khoản vừa bị
        /// khóa bị cắt session ngay ở request tiếp theo, đổi vai cũng có
        /// hiệu lực ngay thay vì chờ session hết hạn.</summary>
        public static void RequireRole(params string[] allowedRoles)
        {
            var ctx = HttpContext.Current;
            if (!IsLoggedIn)
            {
                ctx.Response.Redirect("~/Account/Login.aspx?returnUrl=" +
                    HttpUtility.UrlEncode(ctx.Request.RawUrl), true);
                return;
            }
            var rows = DataAccess.Query(
                "SELECT r.Name AS RoleName FROM Users u " +
                "JOIN Roles r ON r.RoleId=u.RoleId " +
                "WHERE u.UserId=@uid AND u.IsActive=1",
                DataAccess.Param("@uid", CurrentUserId.Value));
            if (rows.Rows.Count == 0)
            {
                SignOut();
                ctx.Response.Redirect("~/Account/Login.aspx?error=locked", true);
                return;
            }
            string freshRole = Convert.ToString(rows.Rows[0]["RoleName"]);
            ctx.Session["Role"] = freshRole;
            foreach (var role in allowedRoles)
                if (string.Equals(role, freshRole, StringComparison.OrdinalIgnoreCase)) return;
            ctx.Response.Redirect("~/Default.aspx?error=forbidden", true);
        }

        public static string HomeForRole(string role)
        {
            if (role == Roles.Admin) return "~/Admin/Dashboard.aspx";
            if (role == Roles.Technician) return "~/Tech/Nodes.aspx";
            return "~/Customer/MyMachines.aspx";
        }
    }

    /// <summary>Ghi nhật ký thao tác quan trọng vào AuditLogs.</summary>
    public static class AuditLog
    {
        public static void Write(string action, string detail)
        {
            try
            {
                DataAccess.Execute(
                    "INSERT INTO AuditLogs(UserId, Action, Detail, IpAddress) VALUES(@uid,@action,@detail,@ip)",
                    DataAccess.Param("@uid", (object)AuthHelper.CurrentUserId ?? DBNull.Value),
                    DataAccess.Param("@action", action),
                    DataAccess.Param("@detail", detail),
                    DataAccess.Param("@ip", HttpContext.Current.Request.UserHostAddress));
            }
            catch { /* log lỗi không được làm sập nghiệp vụ chính */ }
        }
    }
}
