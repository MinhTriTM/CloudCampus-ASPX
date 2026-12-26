<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="CloudCampus.Register" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng ký - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-wrap"><div class="card auth-card">
<span class="auth-ico">🎓</span>
<h2>Đăng ký tài khoản sinh viên</h2>
<p class="sub">Tạo tài khoản để thuê VPS, GPU, lưu trữ và gói API theo nhu cầu học tập.</p>
<asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
<asp:Label ID="lblRef" runat="server" CssClass="msg-info" Visible="false" />
<label>Họ tên</label><asp:TextBox ID="txtName" runat="server" />
<label>Email</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" />
<label>Mật khẩu (tối thiểu 8 ký tự)</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
<asp:Button ID="btnRegister" runat="server" Text="Đăng ký" CssClass="btn btn-block" OnClick="btnRegister_Click" />
<p class="foot">Đã có tài khoản? <a href="Login.aspx">Đăng nhập</a></p>
</div></div>
</asp:Content>
