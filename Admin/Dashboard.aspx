<%@ Page Title="Quản trị" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="CloudCampus.AdminDashboard" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quản trị - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị">
    <a href="Dashboard.aspx" class="active">Tổng quan</a>
    <a href="Plans.aspx">Gói</a>
    <a href="Nodes.aspx">Node</a>
    <a href="Users.aspx">Người dùng</a>
    <a href="Monitoring.aspx">Giám sát</a>
    <a href="Coupons.aspx">Mã giảm giá</a>
    <a href="Reports.aspx">Báo cáo</a>
    <a href="AuditLogs.aspx">Nhật ký</a>
    <a href="/Tech/Tickets.aspx">Ticket</a>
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
    <p class="muted">Doanh thu ròng (thuê/gia hạn/Docker GPU đã trừ hoàn tiền hủy máy).</p>
    <asp:Literal ID="litRevenueChart" runat="server" />
</div>

<div class="cmd-log-win" style="margin-top:16px" role="region" aria-label="Nhật ký thao tác gần đây">
    <div class="cmd-log-bar">
        <div class="cmd-log-dots" aria-hidden="true">
            <span class="dot-r"></span><span class="dot-y"></span><span class="dot-g"></span>
        </div>
        <span class="cmd-log-title">C:\CloudCampus\Logs&gt; audit --tail 20</span>
        <a href="AuditLogs.aspx" class="cmd-log-link">Xem tất cả →</a>
    </div>
    <div class="cmd-log-body">
        <asp:Literal ID="litAuditCmd" runat="server" />
        <div class="cmd-log-prompt"><span>C:\CloudCampus\Logs&gt;</span> <span class="cmd-log-cursor" aria-hidden="true">_</span></div>
    </div>
</div>
</asp:Content>
