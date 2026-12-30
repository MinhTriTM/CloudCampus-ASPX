using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminAuditLogs : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireRole(Roles.Admin);
            if (!IsPostBack)
            {
                Bind();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            Bind();
        }

        private void Bind()
        {
            // Chỉ ghép mảnh WHERE cố định; mọi giá trị lọc đều qua SqlParameter.
            // Không nạp toàn bộ bảng Users vào DropDownList để đảm bảo scale 10.000+ user.
            var where = new List<string>();
            var parameters = new List<SqlParameter>();

            string action = txtAction.Text.Trim();
            if (action.Length > 0)
            {
                where.Add("a.Action LIKE '%' + @action + '%'");
                parameters.Add(DataAccess.Param("@action", action));
            }
            string email = txtUserEmail.Text.Trim();
            if (email.Length > 0)
            {
                where.Add("u.Email LIKE '%' + @email + '%'");
                parameters.Add(DataAccess.Param("@email", email));
            }
            string ip = txtIp.Text.Trim();
            if (ip.Length > 0)
            {
                where.Add("a.IpAddress LIKE @ip + '%'");
                parameters.Add(DataAccess.Param("@ip", ip));
            }

            string sql =
                "SELECT TOP 200 a.CreatedAt, a.Action, a.Detail, a.IpAddress, " +
                "ISNULL(u.Email, N'(hệ thống)') AS UserEmail " +
                "FROM AuditLogs a LEFT JOIN Users u ON u.UserId=a.UserId" +
                (where.Count > 0 ? " WHERE " + string.Join(" AND ", where.ToArray()) : "") +
                " ORDER BY a.AuditId DESC";
            gv.DataSource = DataAccess.Query(sql, parameters.ToArray());
            gv.DataBind();
        }
    }
}
