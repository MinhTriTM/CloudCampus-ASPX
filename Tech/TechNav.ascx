<%@ Control Language="C#" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<script runat="server">
    protected bool IsAdminUser
    {
        get { return CloudCampus.AuthHelper.IsLoggedIn && CloudCampus.AuthHelper.CurrentRole == CloudCampus.Roles.Admin; }
    }
</script>
<% if (IsAdminUser) { %>
    <uc:AdminNav runat="server" />
<% } %>
