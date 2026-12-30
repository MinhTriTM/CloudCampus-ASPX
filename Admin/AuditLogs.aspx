<%@ Page Title="Nhật ký hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="AuditLogs.aspx.cs" Inherits="CloudCampus.AdminAuditLogs" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Nhật ký hệ thống - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Monitoring.aspx">Giám sát</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="AuditLogs.aspx" class="active">Nhật ký</a><a href="/Tech/Tickets.aspx">Ticket</a></nav>
<div class="page-head"><h2>Nhật ký hệ thống</h2></div>
<div class="filter-bar">
<div class="field"><label>Hành động chứa</label>
<asp:TextBox ID="txtAction" runat="server" MaxLength="100" placeholder="VD: Login, Deposit, Rent" /></div>
<div class="field"><label>Email người dùng</label>
<asp:TextBox ID="txtUserEmail" runat="server" MaxLength="120" placeholder="VD: user@cloudcampus.local" /></div>
<div class="field"><label>Địa chỉ IP</label>
<asp:TextBox ID="txtIp" runat="server" MaxLength="64" placeholder="VD: 127.0.0.1" /></div>
<asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn secondary" OnClick="btnFilter_Click" />
</div>
<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 EmptyDataText="Không có nhật ký nào khớp bộ lọc."><Columns>
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm:ss}" />
<asp:BoundField DataField="UserEmail" HeaderText="Người dùng" HtmlEncode="true" />
<asp:BoundField DataField="Action" HeaderText="Hành động" HtmlEncode="true" />
<asp:BoundField DataField="Detail" HeaderText="Chi tiết" HtmlEncode="true" />
<asp:BoundField DataField="IpAddress" HeaderText="IP" HtmlEncode="true" />
</Columns></asp:GridView></div>
</asp:Content>
