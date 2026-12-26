<%@ Page Title="Đổi mật khẩu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ChangePassword.aspx.cs" Inherits="CloudCampus.ChangePassword" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đổi mật khẩu - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-wrap"><div class="card auth-card">
<span class="auth-ico">🔒</span>
<h2>Đổi mật khẩu</h2>
<p class="sub">Mật khẩu được băm PBKDF2 + salt, hệ thống không lưu mật khẩu gốc.
Đổi xong vẫn giữ đăng nhập trên phiên hiện tại.</p>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<label>Mật khẩu hiện tại</label><asp:TextBox ID="txtCurrent" runat="server" TextMode="Password" />
<label>Mật khẩu mới (tối thiểu 8 ký tự)</label><asp:TextBox ID="txtNew" runat="server" TextMode="Password" />
<label>Nhập lại mật khẩu mới</label><asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" />
<asp:Button ID="btnChange" runat="server" Text="Đổi mật khẩu" CssClass="btn btn-block" OnClick="btnChange_Click" />
</div></div>
</asp:Content>
