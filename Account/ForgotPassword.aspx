<%@ Page Title="Quên mật khẩu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quên mật khẩu - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-wrap"><div class="card auth-card">
<span class="auth-ico">✉</span>
<h2>Quên mật khẩu</h2>
<p class="sub">Trang mô phỏng cho bản demo: hệ thống chưa gửi email đặt lại mật khẩu thật.</p>
<div class="msg-info">Để lấy lại quyền truy cập, vui lòng liên hệ quản trị viên
(admin) của CloudCampus kèm email đăng ký để được cấp lại mật khẩu.
Tài khoản mẫu demo xem trong README của dự án.</div>
<a class="btn btn-block" href="Login.aspx">Quay lại đăng nhập</a>
<p class="foot">Chưa có tài khoản? <a href="Register.aspx">Đăng ký</a></p>
</div></div>
</asp:Content>
