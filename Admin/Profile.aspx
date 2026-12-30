<%@ Page Title="Hồ sơ quản trị viên" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="CloudCampus.AdminProfile" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hồ sơ quản trị viên - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
<div class="page-head-row">
    <div class="page-head">
        <h2>Hồ sơ cá nhân <asp:Label ID="lblCode" runat="server" /></h2>
    </div>
    <div class="page-actions">
        <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
        <asp:Button ID="btnLogout" runat="server" Text="Đăng xuất" CssClass="btn ghost btn-sm" OnClick="btnLogout_Click" CausesValidation="false" />
    </div>
</div>

<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="md-grid" style="grid-template-columns:repeat(2, minmax(0,1fr));max-width:920px">
    <div class="card md-card">
        <div class="md-card-head">
            <span class="md-head-ico md-ico-blue" aria-hidden="true">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
            </span>
            <h3>Thông tin tài khoản</h3>
        </div>
        <div class="md-kv-list">
            <div class="md-kv"><span class="md-kv-k">Họ tên</span><span class="md-kv-v"><asp:Label ID="lblFullName" runat="server" /></span></div>
            <div class="md-kv"><span class="md-kv-k">Email</span><span class="md-kv-v"><asp:Label ID="lblEmail" runat="server" /></span></div>
            <div class="md-kv"><span class="md-kv-k">Số điện thoại</span><span class="md-kv-v"><asp:Label ID="lblPhone" runat="server" /></span></div>
            <div class="md-kv"><span class="md-kv-k">Vai trò</span><span class="md-kv-v"><span class="badge running"><asp:Label ID="lblRole" runat="server" /></span></span></div>
            <div class="md-kv"><span class="md-kv-k">Ngày tạo</span><span class="md-kv-v"><asp:Label ID="lblCreatedAt" runat="server" /></span></div>
        </div>
        <div style="display:flex;gap:8px;margin-top:8px;flex-wrap:wrap">
            <button type="button" class="btn secondary btn-sm" data-theme-choice="light" onclick="ccSetTheme('light')">Sáng</button>
            <button type="button" class="btn secondary btn-sm" data-theme-choice="dark" onclick="ccSetTheme('dark')">Tối</button>
        </div>
    </div>

    <div class="card md-card">
        <div class="md-card-head">
            <span class="md-head-ico md-ico-emerald" aria-hidden="true">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 20h9"/><path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/></svg>
            </span>
            <h3>Cập nhật thông tin</h3>
        </div>
        <label style="margin-top:0">Họ và tên</label>
        <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" />
        <label>Số điện thoại</label>
        <asp:TextBox ID="txtPhone" runat="server" MaxLength="20" placeholder="VD: 0901234567" />
        <asp:Button ID="btnSave" runat="server" Text="Lưu hồ sơ" CssClass="btn" OnClick="btnSave_Click" />
    </div>
</div>
</asp:Content>
