<%@ Page Title="Hồ sơ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="CloudCampus.CustomerProfile" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hồ sơ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head">
    <h2>Hồ sơ cá nhân</h2>
    <p>Quản lý thông tin liên hệ, giao diện hiển thị và bảo mật tài khoản. Email và vai trò được hệ thống bảo vệ cố định.</p>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="pf-layout">
    <!-- Cột trái: Avatar lớn + thông tin tóm tắt giống VisionCleanse -->
    <aside class="pf-aside">
        <div class="pf-avatar-wrap">
            <div class="pf-avatar" aria-hidden="true">
                <asp:Label ID="lblInitials" runat="server" Text="SV" />
            </div>
        </div>

        <div class="pf-identity">
            <h3 class="pf-name"><asp:Label ID="lblDisplayName" runat="server" /></h3>
            <span class="pf-role-pill"><asp:Label ID="lblRole" runat="server" /></span>
        </div>

        <div class="pf-meta">
            <div class="pf-meta-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg>
                <span><asp:Label ID="lblEmail" runat="server" /></span>
            </div>
            <div class="pf-meta-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 16.92z"/></svg>
                <span><asp:Label ID="lblPhoneView" runat="server" Text="Chưa cập nhật" /></span>
            </div>
            <div class="pf-meta-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                <span>Tham gia: <asp:Label ID="lblCreatedAt" runat="server" /></span>
            </div>
        </div>

        <div class="pf-aside-actions">
            <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx" style="justify-content:center">Đổi mật khẩu</a>
            <asp:Button ID="btnLogout" runat="server" Text="Đăng xuất" CssClass="btn ghost btn-sm" OnClick="btnLogout_Click" CausesValidation="false" />
        </div>
    </aside>

    <!-- Cột phải: Thống kê + Chỉnh sửa thông tin + Giao diện -->
    <section class="pf-main">
        <div class="pf-stats">
            <div class="pf-stat-card">
                <span class="pf-stat-label">Máy ảo đang dùng</span>
                <strong class="pf-stat-val"><asp:Label ID="lblVmCount" runat="server" Text="0" /></strong>
            </div>
            <div class="pf-stat-card">
                <span class="pf-stat-label">Số dư ví</span>
                <strong class="pf-stat-val"><asp:Label ID="lblBalance" runat="server" Text="0 đ" /></strong>
            </div>
            <div class="pf-stat-card">
                <span class="pf-stat-label">Hóa đơn</span>
                <strong class="pf-stat-val"><asp:Label ID="lblInvoiceCount" runat="server" Text="0" /></strong>
            </div>
        </div>

        <div class="card pf-card">
            <h3>Thông tin cá nhân</h3>
            <div class="pf-form-grid">
                <div>
                    <label>Họ và tên</label>
                    <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" />
                </div>
                <div>
                    <label>Số điện thoại</label>
                    <asp:TextBox ID="txtPhone" runat="server" MaxLength="20" TextMode="Phone" placeholder="Ví dụ: 0901234567" />
                </div>
            </div>
            <div style="margin-top:14px">
                <asp:Button ID="btnSave" runat="server" Text="Lưu thay đổi" CssClass="btn" OnClick="btnSave_Click" />
            </div>
        </div>

        <div class="card pf-card">
            <h3>Giao diện hiển thị</h3>
            <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:10px">
                <button type="button" class="btn secondary btn-sm" data-theme-choice="light" onclick="ccSetTheme('light')">Sáng</button>
                <button type="button" class="btn secondary btn-sm" data-theme-choice="dark" onclick="ccSetTheme('dark')">Tối</button>
            </div>
        </div>

        <div class="card pf-card">
            <h3>Bảo mật tài khoản</h3>
            <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:10px">
                <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
                <a class="btn secondary btn-sm" href="/Customer/ApiKeys.aspx">Quản lý API Keys</a>
            </div>
        </div>
    </section>
</div>
</asp:Content>
