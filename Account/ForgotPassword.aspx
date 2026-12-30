<%@ Page Title="Quên mật khẩu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Quên mật khẩu - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-wrap"><div class="card auth-card">
    <span class="auth-ico" aria-hidden="true">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>
        </svg>
    </span>
    <h2>Khôi phục mật khẩu</h2>
    <p class="sub">Trang mô phỏng cho bản demo: hệ thống chưa gửi email đặt lại mật khẩu thật.</p>
    <div class="msg-info">Để lấy lại quyền truy cập, vui lòng liên hệ quản trị viên (admin) của CloudCampus kèm email đăng ký để được cấp lại mật khẩu. Bạn cũng có thể dùng 3 nút điền nhanh tài khoản Demo ở trang Đăng nhập.</div>
    <a class="btn btn-block" href="Login.aspx">Quay lại đăng nhập</a>
    <p class="foot">Chưa có tài khoản? <a href="Register.aspx">Đăng ký tài khoản mới</a></p>
</div></div>
</asp:Content>
