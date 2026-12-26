<%@ Page Title="Hồ sơ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="CloudCampus.CustomerProfile" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Hồ sơ - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Hồ sơ của tôi</h2>
<p>Thông tin tài khoản của bạn; email và vai trò do hệ thống quản lý, không sửa tại đây.</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />
<div class="card form-card">
<p><strong>Email:</strong> <asp:Label ID="lblEmail" runat="server" /></p>
<p><strong>Vai trò:</strong> <asp:Label ID="lblRole" runat="server" /></p>
<p><strong>Ngày tạo tài khoản:</strong> <asp:Label ID="lblCreatedAt" runat="server" /></p>
<label>Họ tên</label>
<asp:TextBox ID="txtFullName" runat="server" MaxLength="100" />
<label>Số điện thoại</label>
<asp:TextBox ID="txtPhone" runat="server" MaxLength="20" TextMode="Phone" placeholder="Ví dụ: 0901234567" />
<asp:Button ID="btnSave" runat="server" Text="Lưu thay đổi" CssClass="btn" OnClick="btnSave_Click" />
<a class="btn secondary" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
</div>
</asp:Content>
