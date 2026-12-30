<%@ Page Title="Quản trị" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="CloudCampus.AdminDashboard" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản trị - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị">
    <a href="Dashboard.aspx" class="active">Tổng quan</a>
    <a href="Plans.aspx">Gói dịch vụ</a>
    <a href="Nodes.aspx">Node vật lý</a>
    <a href="Users.aspx">Người dùng</a>
    <a href="Coupons.aspx">Mã giảm giá</a>
    <a href="Reports.aspx">Báo cáo</a>
</nav>

<div class="page-head">
    <h2>Tổng quan điều hành hệ thống</h2>
    <p>Theo dõi tức thời quy mô người dùng, máy ảo đang chạy, doanh thu hóa đơn và các yêu cầu hỗ trợ đang mở.</p>
</div>

<div class="kpi-grid">
    <div class="kpi">
        <p class="kpi-label">Tổng người dùng</p>
        <p class="kpi-value"><asp:Label ID="lblUsers" runat="server" /></p>
        <p class="kpi-note">Tài khoản đăng ký trên hệ thống</p>
    </div>
    <div class="kpi kpi-teal">
        <p class="kpi-label">Máy đang chạy</p>
        <p class="kpi-value"><asp:Label ID="lblVms" runat="server" /></p>
        <p class="kpi-note">Trạng thái Running trên các Node</p>
    </div>
    <div class="kpi kpi-indigo">
        <p class="kpi-label">Doanh thu hóa đơn</p>
        <p class="kpi-value"><asp:Label ID="lblRevenue" runat="server" /></p>
        <p class="kpi-note">Tổng giá trị hóa đơn đã thanh toán</p>
    </div>
    <div class="kpi kpi-amber">
        <p class="kpi-label">Ticket đang mở</p>
        <p class="kpi-value"><asp:Label ID="lblTickets" runat="server" /></p>
        <p class="kpi-note">Yêu cầu cần kỹ thuật viên xử lý</p>
    </div>
</div>

<div class="card">
    <h3>Doanh thu 6 tháng gần nhất</h3>
    <p class="muted">Tổng tiền thuê/gia hạn trừ từ ví khách (Transactions âm), chưa trừ hoàn tiền. Biểu đồ cột ngang vẽ bằng CSS thuần siêu nhẹ.</p>
    <asp:Literal ID="litRevenueChart" runat="server" />
</div>

<h3 style="margin-top:8px">Nhật ký thao tác gần đây</h3>
<div class="table-wrap">
    <asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false">
        <Columns>
            <asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            <asp:BoundField DataField="Action" HeaderText="Hành động" />
            <asp:BoundField DataField="Detail" HeaderText="Chi tiết" HtmlEncode="true" />
            <asp:BoundField DataField="IpAddress" HeaderText="IP" />
        </Columns>
    </asp:GridView>
</div>
</asp:Content>
