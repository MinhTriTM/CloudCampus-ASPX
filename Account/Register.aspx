<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="CloudCampus.Register" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng ký - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<div class="card" style="max-width:460px;margin:auto"><h2>Đăng ký tài khoản sinh viên</h2>
<asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
<label>Họ tên</label><asp:TextBox ID="txtName" runat="server" />
<label>Email</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" />
<label>Mật khẩu (tối thiểu 8 ký tự)</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
<asp:Button ID="btnRegister" runat="server" Text="Đăng ký" CssClass="btn" OnClick="btnRegister_Click" /></div>
</asp:Content>
