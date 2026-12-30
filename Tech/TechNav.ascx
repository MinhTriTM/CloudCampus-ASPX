<%@ Control Language="C#" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<script runat="server">
    protected bool IsAdminUser
    {
        get { return CloudCampus.AuthHelper.IsLoggedIn && CloudCampus.AuthHelper.CurrentRole == CloudCampus.Roles.Admin; }
    }
    protected string TechClass(string key)
    {
        var path = (Request.AppRelativeCurrentExecutionFilePath ?? "").ToLowerInvariant();
        return path.EndsWith("/tech/" + key + ".aspx") ? "active" : "";
    }
</script>
<% if (IsAdminUser) { %>
    <uc:AdminNav runat="server" />
<% } else { %>
<nav class="subnav" aria-label="Điều hướng kỹ thuật">
    <a href="/Tech/Nodes.aspx" class="<%= TechClass("nodes") %>">Node</a>
    <a href="/Tech/Tickets.aspx" class="<%= TechClass("tickets") %>">Ticket</a>
    <a href="/Tech/Orders.aspx" class="<%= TechClass("orders") %>">Đơn hàng</a>
    <a href="/Tech/Plans.aspx" class="<%= TechClass("plans") %>">Gói dịch vụ</a>
    <a href="/Tech/Users.aspx" class="<%= TechClass("users") %>">Người dùng</a>
    <a href="/Tech/Chat.aspx" class="<%= TechClass("chat") %>">Chat hỗ trợ</a>
</nav>
<% } %>
