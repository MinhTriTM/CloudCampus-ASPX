using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CloudCampus
{
    public partial class AdminUsers : Page
    {

        protected void Page_Load(object sender, EventArgs e)
        { AuthHelper.RequireRole(Roles.Admin); if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gv.DataSource = DataAccess.Query(
                "SELECT u.*, r.Name AS RoleName FROM Users u JOIN Roles r ON r.RoleId=u.RoleId ORDER BY u.UserId");
            gv.DataBind();
        }

        protected string FormatPresence(object lastSeenObj)
        {
            bool online = false;
            if (lastSeenObj != null && lastSeenObj != DBNull.Value)
            {
                var dt = Convert.ToDateTime(lastSeenObj);
                online = (DateTime.Now - dt).TotalMinutes <= 5;
            }
            if (online)
                return "<span class=\"badge running\" style=\"display:inline-flex;align-items:center;gap:5px\"><span style=\"width:7px;height:7px;border-radius:99px;background:#10b981;display:inline-block\"></span>Online</span>";
            return "<span class=\"badge stopped\" style=\"display:inline-flex;align-items:center;gap:5px\"><span style=\"width:7px;height:7px;border-radius:99px;background:#94a3b8;display:inline-block\"></span>Offline</span>";
        }

        protected string FormatLastSeen(object lastSeenObj)
        {
            if (lastSeenObj == null || lastSeenObj == DBNull.Value)
                return "<span class=\"muted\">Chưa ghi nhận</span>";
            var dt = Convert.ToDateTime(lastSeenObj);
            var diff = DateTime.Now - dt;
            if (diff.TotalSeconds < 60) return "Vừa xong";
            if (diff.TotalMinutes < 60) return ((int)diff.TotalMinutes) + " phút trước";
            return dt.ToString("dd/MM/yyyy HH:mm");
        }
        protected void gv_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Toggle") return;
            DataAccess.Execute("UPDATE Users SET IsActive=1-IsActive WHERE UserId=@id",
                DataAccess.Param("@id", Convert.ToInt32(e.CommandArgument)));
            AuditLog.Write("ToggleUser", e.CommandArgument.ToString());
            Bind();
        }
    }
}
