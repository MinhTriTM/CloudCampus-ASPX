<%@ Page Title="Hồ sơ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="CloudCampus.CustomerProfile" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hồ sơ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head">
        <h2>Hồ sơ tài khoản</h2>
        <p>Quản lý thông tin liên hệ cá nhân; email và vai trò được hệ thống bảo vệ cố định.</p>
    </div>
    <div class="page-actions">
        <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu bảo mật</a>
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="card form-card">
    <div class="kv-list" style="margin:0 0 20px">
        <div class="kv-item"><span>Email đăng nhập</span><strong><asp:Label ID="lblEmail" runat="server" /></strong></div>
        <div class="kv-item"><span>Vai trò hệ thống</span><strong><asp:Label ID="lblRole" runat="server" /></strong></div>
        <div class="kv-item" style="grid-column:1 / -1"><span>Ngày tạo tài khoản</span><strong><asp:Label ID="lblCreatedAt" runat="server" /></strong></div>
    </div>

    <label>Họ và tên</label>
    <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" />
    <label>Số điện thoại</label>
    <asp:TextBox ID="txtPhone" runat="server" MaxLength="20" TextMode="Phone" placeholder="Ví dụ: 0901234567" />
    <div style="display:flex;gap:10px;flex-wrap:wrap">
        <asp:Button ID="btnSave" runat="server" Text="Lưu thay đổi" CssClass="btn" OnClick="btnSave_Click" />
        <a class="btn ghost" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
    </div>
</div>

<div class="card form-card" style="margin-top:18px">
    <h3>Giao diện hiển thị</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <button type="button" class="btn secondary btn-sm" data-theme-choice="light" onclick="ccSetTheme('light')">Sáng</button>
        <button type="button" class="btn secondary btn-sm" data-theme-choice="dark" onclick="ccSetTheme('dark')">Tối</button>
    </div>
</div>

<div class="card form-card" style="margin-top:18px">
    <h3>Tài khoản</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
        <asp:Button ID="btnLogout" runat="server" Text="Đăng xuất" CssClass="btn ghost btn-sm" OnClick="btnLogout_Click" CausesValidation="false" />
    </div>
</div>
</asp:Content>
