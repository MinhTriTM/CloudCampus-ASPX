<%@ Page Title="Cài đặt kỹ thuật viên" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Settings.aspx.cs" Inherits="CloudCampus.TechSettings" %>
<%@ Register Src="~/Tech/TechNav.ascx" TagPrefix="uc" TagName="TechNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Cài đặt - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:TechNav runat="server" />
<div class="page-head"><h2>Cài đặt</h2></div>

<div class="card form-card" style="margin-bottom:18px">
    <h3>Giao diện hiển thị</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <button type="button" class="btn secondary btn-sm" data-theme-choice="light" onclick="ccSetTheme('light')">Sáng</button>
        <button type="button" class="btn secondary btn-sm" data-theme-choice="dark" onclick="ccSetTheme('dark')">Tối</button>
    </div>
</div>

<div class="card form-card" style="margin-bottom:18px">
    <h3>Tài khoản &amp; Bảo mật</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <a class="btn secondary btn-sm" href="Profile.aspx">Hồ sơ cá nhân</a>
        <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
        <asp:Button ID="btnLogout" runat="server" Text="Đăng xuất" CssClass="btn ghost btn-sm" OnClick="btnLogout_Click" CausesValidation="false" />
    </div>
</div>
</asp:Content>
