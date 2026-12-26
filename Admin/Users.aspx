<%@ Page Title="Người dùng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="CloudCampus.AdminUsers" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Người dùng - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<p><a href="Dashboard.aspx">Tổng quan</a> · <a href="Plans.aspx">Gói</a> ·
<a href="Nodes.aspx">Node</a> · <a href="Users.aspx">Người dùng</a> ·
<a href="Coupons.aspx">Mã giảm giá</a> · <a href="Reports.aspx">Báo cáo</a></p>
<h2>Người dùng</h2>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="UserId" OnRowCommand="gv_RowCommand"><Columns>
<asp:BoundField DataField="UserId" HeaderText="#" />
<asp:BoundField DataField="FullName" HeaderText="Họ tên" HtmlEncode="true" />
<asp:BoundField DataField="Email" HeaderText="Email" HtmlEncode="true" />
<asp:BoundField DataField="RoleName" HeaderText="Vai trò" />
<asp:BoundField DataField="IsActive" HeaderText="Hoạt động" />
<asp:TemplateField><ItemTemplate>
<asp:Button runat="server" Text="Khóa/Mở" CssClass="btn secondary" CommandName="Toggle"
 CommandArgument='<%# Eval("UserId") %>' /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView>
</asp:Content>
