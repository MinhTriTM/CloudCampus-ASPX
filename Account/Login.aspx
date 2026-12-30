<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="CloudCampus.Login" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng nhập - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-split">
    <div class="auth-aside">
        <div>
            <span class="status-pill"><span class="status-dot"></span>CloudCampus Console</span>
            <h2>Quản lý toàn bộ VPS &amp; GPU sinh viên tại một nơi</h2>
            <p>Đăng nhập để khởi tạo máy ảo, chạy container Docker GPU theo giờ, nạp ví điện tử và theo dõi hóa đơn minh bạch.</p>
            <ul class="auth-perks">
                <li>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Tài khoản Customer demo có sẵn <strong>500.000 đ</strong> trong ví để thuê thử ngay</span>
                </li>
                <li>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Bảo mật xác thực PBKDF2-SHA256 100.000 vòng + chống SQL Injection</span>
                </li>
                <li>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Phân quyền rõ ràng cho Sinh viên, Quản trị viên và Kỹ thuật viên</span>
                </li>
            </ul>
        </div>
        <div class="mono" style="font-size:12px;color:#94A3B8;margin-top:24px">
            Mẹo: Nhấn Ctrl + K sau khi đăng nhập để tìm nhanh mọi chức năng.
        </div>
    </div>

    <div class="auth-panel">
        <span class="auth-ico" aria-hidden="true">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"/>
            </svg>
        </span>
        <h2>Đăng nhập tài khoản</h2>
        <p class="sub">Chào mừng bạn quay lại bảng điều khiển CloudCampus.</p>
        <asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
        <label>Email</label>
        <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" placeholder="name@cloudcampus.local" />
        <label>Mật khẩu</label>
        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Nhập mật khẩu của bạn" />
        <asp:Button ID="btnLogin" runat="server" Text="Đăng nhập vào Console" CssClass="btn btn-block" OnClick="btnLogin_Click" />

        <div class="demo-quick">
            <p class="demo-quick-title">Điền nhanh tài khoản Demo (1 chạm)</p>
            <div class="demo-quick-grid">
                <button type="button" class="demo-btn" onclick="ccFillDemo('user@cloudcampus.local','User@123')">
                    Sinh viên<span>Ví 500.000 đ</span>
                </button>
                <button type="button" class="demo-btn" onclick="ccFillDemo('admin@cloudcampus.local','Admin@123')">
                    Quản trị<span>Full Admin</span>
                </button>
                <button type="button" class="demo-btn" onclick="ccFillDemo('tech@cloudcampus.local','Tech@123')">
                    Kỹ thuật<span>Node &amp; Ticket</span>
                </button>
            </div>
        </div>

        <p class="foot"><a href="ForgotPassword.aspx">Quên mật khẩu?</a> · Chưa có tài khoản? <a href="Register.aspx">Đăng ký ngay</a></p>
    </div>
</div>
</asp:Content>
