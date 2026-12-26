<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="CloudCampus.Login" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng nhập - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-wrap"><div class="card auth-card">
<span class="auth-ico">☁</span>
<h2>Đăng nhập</h2>
<p class="sub">Chào mừng bạn quay lại CloudCampus — cloud cho sinh viên.</p>
<asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
<label>Email</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" />
<label>Mật khẩu</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
<asp:Button ID="btnLogin" runat="server" Text="Đăng nhập" CssClass="btn btn-block" OnClick="btnLogin_Click" />
<p class="foot"><a href="ForgotPassword.aspx">Quên mật khẩu?</a></p>
<p class="foot">Chưa có tài khoản? <a href="Register.aspx">Đăng ký</a></p>
</div></div>
</asp:Content>
