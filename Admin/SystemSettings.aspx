<%@ Page Title="Cài đặt hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="SystemSettings.aspx.cs" Inherits="CloudCampus.AdminSystemSettings" %>
<%@ Register Src="~/Admin/AdminNav.ascx" TagPrefix="uc" TagName="AdminNav" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Cài đặt hệ thống - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<uc:AdminNav runat="server" />
<div class="page-head"><h2>Cài đặt hệ thống</h2></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="card form-card" style="margin-bottom:18px">
    <h3>Giao diện hiển thị</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <button type="button" class="btn secondary btn-sm" data-theme-choice="light" onclick="ccSetTheme('light')">Sáng</button>
        <button type="button" class="btn secondary btn-sm" data-theme-choice="dark" onclick="ccSetTheme('dark')">Tối</button>
    </div>
</div>

<div class="card form-card" style="margin-bottom:18px">
    <h3>Tài khoản</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
        <asp:Button ID="btnLogout" runat="server" Text="Đăng xuất" CssClass="btn ghost btn-sm" OnClick="btnLogout_Click" CausesValidation="false" />
    </div>
</div>

<div class="card form-card"><h3>Cài đặt</h3>
<label style="display:flex;align-items:center;gap:8px;margin:8px 0 12px;cursor:pointer"><asp:CheckBox ID="chkMaintenance" runat="server" /> <span>Bật bảo trì</span></label>
<label style="display:block;margin-top:6px">Nội dung thông báo bảo trì</label>
<asp:TextBox ID="txtMaintenanceMessage" runat="server" MaxLength="300" TextMode="MultiLine" Rows="3" />
<label>Giảm kỳ 3 tháng (%)</label>
<asp:TextBox ID="txtDiscount3" runat="server" MaxLength="3" />
<label>Giảm kỳ 6 tháng (%)</label>
<asp:TextBox ID="txtDiscount6" runat="server" MaxLength="3" />
<label>Giảm kỳ 12 tháng (%)</label>
<asp:TextBox ID="txtDiscount12" runat="server" MaxLength="3" />
<label>Thưởng giới thiệu (đ/người)</label>
<asp:TextBox ID="txtReferralReward" runat="server" MaxLength="10" />
<asp:Button ID="btnSave" runat="server" Text="Lưu cài đặt" CssClass="btn" OnClick="btnSave_Click" /></div>
</asp:Content>
