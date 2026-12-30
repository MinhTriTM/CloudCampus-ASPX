<%@ Page Title="Người dùng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Users.aspx.cs" Inherits="CloudCampus.AdminUsers" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Người dùng - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx" class="active">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="AuditLogs.aspx">Nhật ký</a></nav>
<div class="page-head"><h2>Người dùng</h2>
<p>Quản lý tài khoản và vai trò; khóa tài khoản sẽ chặn đăng nhập ngay.</p></div>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="UserId" OnRowCommand="gv_RowCommand"><Columns>
<asp:TemplateField HeaderText="Mã KH">
    <ItemTemplate>
        <code class="mono"><%# CloudCampus.EntityCode.CustomerCode(Convert.ToInt32(Eval("UserId"))) %></code>
    </ItemTemplate>
</asp:TemplateField>
<asp:BoundField DataField="FullName" HeaderText="Họ tên" HtmlEncode="true" />
<asp:BoundField DataField="Email" HeaderText="Email" HtmlEncode="true" />
<asp:TemplateField HeaderText="Vai trò"><ItemTemplate>
<span class="badge"><%# Eval("RoleName") %></span>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Hoạt động"><ItemTemplate>
<span class="badge <%# Eval("IsActive").ToString().ToLower() %>"><%# Eval("IsActive") %></span>
</ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
<asp:Button runat="server" Text="Khóa/Mở" CssClass="btn secondary btn-sm" CommandName="Toggle"
 CommandArgument='<%# Eval("UserId") %>' /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>
</asp:Content>
