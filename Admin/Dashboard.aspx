<%@ Page Title="Quản trị" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="CloudCampus.AdminDashboard" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản trị - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<p><a href="Dashboard.aspx">Tổng quan</a> · <a href="Plans.aspx">Gói</a> ·
<a href="Nodes.aspx">Node</a> · <a href="Users.aspx">Người dùng</a> ·
<a href="Coupons.aspx">Mã giảm giá</a> · <a href="Reports.aspx">Báo cáo</a></p>
<h2>Tổng quan hệ thống</h2><div class="grid">
<div class="card"><h3>Người dùng</h3><p class="price"><asp:Label ID="lblUsers" runat="server" /></p></div>
<div class="card"><h3>Máy đang chạy</h3><p class="price"><asp:Label ID="lblVms" runat="server" /></p></div>
<div class="card"><h3>Doanh thu hóa đơn</h3><p class="price"><asp:Label ID="lblRevenue" runat="server" /></p></div>
<div class="card"><h3>Ticket đang mở</h3><p class="price"><asp:Label ID="lblTickets" runat="server" /></p></div></div>
<div class="card"><h3>Doanh thu 6 tháng gần nhất</h3>
<p>Tổng tiền thuê/gia hạn trừ từ ví khách (Transactions âm), chưa trừ hoàn tiền.
Biểu đồ cột ngang vẽ bằng CSS thuần, không dùng thư viện ngoài.</p>
<asp:Literal ID="litRevenueChart" runat="server" />
</div>
<h3>Nhật ký thao tác gần đây</h3>
<asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"><Columns>
<asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
<asp:BoundField DataField="Action" HeaderText="Hành động" />
<asp:BoundField DataField="Detail" HeaderText="Chi tiết" HtmlEncode="true" />
<asp:BoundField DataField="IpAddress" HeaderText="IP" /></Columns></asp:GridView>
</asp:Content>
