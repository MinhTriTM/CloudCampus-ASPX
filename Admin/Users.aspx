<%@ Page Title="Người dùng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Users.aspx.cs" Inherits="CloudCampus.AdminUsers" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Người dùng - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx" class="active">Người dùng</a><a href="Monitoring.aspx">Giám sát</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="AuditLogs.aspx">Nhật ký</a><a href="/Tech/Tickets.aspx">Ticket</a></nav>
<div class="page-head"><h2>Người dùng</h2></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div style="display:grid;grid-template-columns:repeat(3, minmax(0,1fr));gap:10px;margin-bottom:14px">
    <div style="padding:12px 16px;border-radius:12px;background:var(--surface);border:1px solid var(--outline-variant)">
        <div class="muted" style="font-size:12px">Tổng tài khoản</div>
        <strong style="font-size:20px"><asp:Label ID="lblTotalUsers" runat="server" /></strong>
    </div>
    <div style="padding:12px 16px;border-radius:12px;background:var(--surface);border:1px solid var(--outline-variant)">
        <div class="muted" style="font-size:12px">Đang Online (5 phút)</div>
        <strong style="font-size:20px;color:#059669"><asp:Label ID="lblOnlineUsers" runat="server" /></strong>
    </div>
    <div style="padding:12px 16px;border-radius:12px;background:var(--surface);border:1px solid var(--outline-variant)">
        <div class="muted" style="font-size:12px">Đang bị khóa</div>
        <strong style="font-size:20px;color:#dc2626"><asp:Label ID="lblLockedUsers" runat="server" /></strong>
    </div>
</div>

<div class="filter-bar">
    <div class="field" style="flex:2;min-width:220px">
        <label>Tìm kiếm (Tên, Email, Mã KH, IP máy ảo)</label>
        <asp:TextBox ID="txtSearch" runat="server" MaxLength="120" placeholder="VD: user@cloudcampus.local, KH-000003, 10.10." />
    </div>
    <div class="field">
        <label>Vai trò</label>
        <asp:DropDownList ID="ddlRole" runat="server">
            <asp:ListItem Value="">Tất cả vai trò</asp:ListItem>
            <asp:ListItem Value="Customer">Customer</asp:ListItem>
            <asp:ListItem Value="Technician">Technician</asp:ListItem>
            <asp:ListItem Value="Admin">Admin</asp:ListItem>
        </asp:DropDownList>
    </div>
    <div class="field">
        <label>Trạng thái</label>
        <asp:DropDownList ID="ddlStatus" runat="server">
            <asp:ListItem Value="">Tất cả</asp:ListItem>
            <asp:ListItem Value="online">Đang Online</asp:ListItem>
            <asp:ListItem Value="offline">Offline</asp:ListItem>
            <asp:ListItem Value="active">Hoạt động</asp:ListItem>
            <asp:ListItem Value="locked">Đã khóa</asp:ListItem>
        </asp:DropDownList>
    </div>
    <asp:Button ID="btnFilter" runat="server" Text="Tìm &amp; Lọc" CssClass="btn secondary" OnClick="btnFilter_Click" />
</div>

<div class="table-wrap"><asp:GridView ID="gv" runat="server" CssClass="data" AutoGenerateColumns="false"
 DataKeyNames="UserId" OnRowCommand="gv_RowCommand" EmptyDataText="Không tìm thấy người dùng phù hợp."><Columns>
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
<asp:Button runat="server" Text='<%# Convert.ToBoolean(Eval("IsActive")) ? "Khóa" : "Mở khóa" %>'
 CssClass="btn ghost btn-sm" CommandName="Toggle" CommandArgument='<%# Eval("UserId") %>'
 Enabled='<%# Convert.ToInt32(Eval("UserId")) != CloudCampus.AuthHelper.CurrentUserId.Value %>'
 OnClientClick="return confirm('Xác nhận khóa/mở khóa tài khoản này?');" /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div>

<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-top:8px">
    <span class="muted" style="font-size:13px"><asp:Label ID="lblPageInfo" runat="server" /></span>
    <div style="display:inline-flex;gap:8px">
        <asp:Button ID="btnPrev" runat="server" Text="← Trang trước" CssClass="btn secondary btn-sm" OnClick="btnPrev_Click" />
        <asp:Button ID="btnNext" runat="server" Text="Trang sau →" CssClass="btn secondary btn-sm" OnClick="btnNext_Click" />
    </div>
</div>
</asp:Content>
