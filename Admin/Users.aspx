<%@ Page Title="Người dùng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Users.aspx.cs" Inherits="CloudCampus.AdminUsers" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Người dùng - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx" class="active">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="AuditLogs.aspx">Nhật ký</a></nav>
<div class="page-head"><h2>Người dùng</h2></div>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="UserId" OnRowCommand="gv_RowCommand"><Columns>
<asp:TemplateField HeaderText="Mã KH">
    <ItemTemplate>
        <code class="mono"><%# CloudCampus.EntityCode.CustomerCode(Convert.ToInt32(Eval("UserId"))) %></code>
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Họ tên">
    <ItemTemplate>
        <a href='<%# "UserDetail.aspx?id=" + Eval("UserId") %>' style="font-weight:700;color:var(--on-surface);text-decoration:none">
            <%# HttpUtility.HtmlEncode(Eval("FullName")) %>
        </a>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="Email" HeaderText="Email" HtmlEncode="true" />
<asp:TemplateField HeaderText="Vai trò"><ItemTemplate>
<span class="badge"><%# HttpUtility.HtmlEncode(Eval("RoleName")) %></span>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate>
<%# FormatPresence(Eval("LastSeenAt")) %>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Hoạt động lần cuối"><ItemTemplate>
<%# FormatLastSeen(Eval("LastSeenAt")) %>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Tài khoản"><ItemTemplate>
<span class="badge <%# Convert.ToBoolean(Eval("IsActive")) ? "running" : "cancelled" %>">
    <%# Convert.ToBoolean(Eval("IsActive")) ? "Hoạt động" : "Đã khóa" %>
</span>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
<a class="btn secondary btn-sm" href='<%# "UserDetail.aspx?id=" + Eval("UserId") %>'>Chi tiết</a>
<asp:Button runat="server" Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Khóa" : "Mở khóa" %>' CssClass="btn ghost btn-sm" CommandName="Toggle"
 CommandArgument='<%# Eval("UserId") %>' /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
