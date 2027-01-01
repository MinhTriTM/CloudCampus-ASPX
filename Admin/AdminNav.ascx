<%@ Control Language="C#" %>
<script runat="server">
    protected string NavClass(string key)
    {
        var path = (Request.AppRelativeCurrentExecutionFilePath ?? "").ToLowerInvariant();
        bool active = false;
        switch (key)
        {
            case "dashboard": active = path.EndsWith("/admin/dashboard.aspx"); break;
            case "plans": active = path.EndsWith("/admin/plans.aspx") || path.EndsWith("/admin/planadd.aspx") || path.EndsWith("/admin/plandetail.aspx"); break;
            case "nodes": active = path.EndsWith("/admin/nodes.aspx") || path.EndsWith("/admin/nodeadd.aspx"); break;
            case "users": active = path.EndsWith("/admin/users.aspx") || path.EndsWith("/admin/userdetail.aspx"); break;
            case "monitoring": active = path.EndsWith("/admin/monitoring.aspx"); break;
            case "coupons": active = path.EndsWith("/admin/coupons.aspx"); break;
            case "reports": active = path.EndsWith("/admin/reports.aspx"); break;
            case "export": active = path.EndsWith("/admin/exportcsv.aspx"); break;
            case "audit": active = path.EndsWith("/admin/auditlogs.aspx"); break;
            case "settings": active = path.EndsWith("/admin/systemsettings.aspx"); break;
            case "tickets": active = path.EndsWith("/tech/tickets.aspx"); break;
            case "chat": active = path.EndsWith("/tech/chat.aspx"); break;
        }
        return active ? "active" : "";
    }
</script>
<nav class="subnav" aria-label="Điều hướng quản trị">
    <a href="/Admin/Dashboard.aspx" class="<%= NavClass("dashboard") %>">Tổng quan</a>
    <a href="/Admin/Plans.aspx" class="<%= NavClass("plans") %>">Gói</a>
    <a href="/Admin/Nodes.aspx" class="<%= NavClass("nodes") %>">Node</a>
    <a href="/Admin/Users.aspx" class="<%= NavClass("users") %>">Người dùng</a>
    <a href="/Admin/Monitoring.aspx" class="<%= NavClass("monitoring") %>">Giám sát</a>
    <a href="/Admin/Coupons.aspx" class="<%= NavClass("coupons") %>">Mã giảm giá</a>
    <a href="/Admin/Reports.aspx" class="<%= NavClass("reports") %>">Báo cáo</a>
    <a href="/Admin/ExportCsv.aspx" class="<%= NavClass("export") %>">Xuất CSV</a>
    <a href="/Admin/AuditLogs.aspx" class="<%= NavClass("audit") %>">Nhật ký</a>
    <a href="/Tech/Tickets.aspx" class="<%= NavClass("tickets") %>">Ticket</a>
    <a href="/Tech/Chat.aspx" class="<%= NavClass("chat") %>">Chat</a>
</nav>
