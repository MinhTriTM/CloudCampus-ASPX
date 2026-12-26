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
                BindUsers();
                Bind();
            }
        }

        private void BindUsers()
        {
            ddlUser.Items.Clear();
            ddlUser.Items.Add(new ListItem("Tất cả người dùng", ""));
            var users = DataAccess.Query(
                "SELECT UserId, Email FROM Users ORDER BY Email");
            foreach (System.Data.DataRow row in users.Rows)
                ddlUser.Items.Add(new ListItem(
                    Convert.ToString(row["Email"]),
                    Convert.ToInt32(row["UserId"]).ToString()));
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            Bind();
        }

        private void Bind()
        {
            // Chỉ ghép mảnh WHERE cố định; mọi giá trị lọc đều qua SqlParameter.
            var where = new List<string>();
            var parameters = new List<SqlParameter>();

            string action = txtAction.Text.Trim();
            if (action.Length > 0)
            {
                where.Add("a.Action LIKE '%' + @action + '%'");
                parameters.Add(DataAccess.Param("@action", action));
            }
            int userId;
            if (int.TryParse(ddlUser.SelectedValue, out userId))
            {
                where.Add("a.UserId=@uid");
                parameters.Add(DataAccess.Param("@uid", userId));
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
