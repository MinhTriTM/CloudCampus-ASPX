<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="CloudCampus.Login" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng nhập - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<div class="card" style="max-width:460px;margin:auto"><h2>Đăng nhập</h2>
<asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
<label>Email</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" />
<label>Mật khẩu</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
<asp:Button ID="btnLogin" runat="server" Text="Đăng nhập" CssClass="btn" OnClick="btnLogin_Click" />
<p>Chưa có tài khoản? <a href="Register.aspx">Đăng ký</a></p></div>
</asp:Content>
