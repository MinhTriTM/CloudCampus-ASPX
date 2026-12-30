<%@ Page Title="Đổi mật khẩu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ChangePassword.aspx.cs" Inherits="CloudCampus.ChangePassword" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đổi mật khẩu - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-wrap"><div class="card auth-card">
    <span class="auth-ico" aria-hidden="true">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
        </svg>
    </span>
    <h2>Đổi mật khẩu bảo mật</h2>
    <p class="sub">Mật khẩu được băm PBKDF2-SHA256 + salt ngẫu nhiên, hệ thống không lưu mật khẩu gốc. Đổi xong vẫn giữ phiên đăng nhập hiện tại.</p>
    <asp:Label ID="lblMsg" runat="server" Visible="false" />
    <label>Mật khẩu hiện tại</label>
    <asp:TextBox ID="txtCurrent" runat="server" TextMode="Password" />
    <label>Mật khẩu mới (tối thiểu 8 ký tự)</label>
    <asp:TextBox ID="txtNew" runat="server" TextMode="Password" />
    <label>Nhập lại mật khẩu mới</label>
    <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" />
    <asp:Button ID="btnChange" runat="server" Text="Cập nhật mật khẩu" CssClass="btn btn-block" OnClick="btnChange_Click" />
</div></div>
</asp:Content>
