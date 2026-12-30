<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Register.aspx.cs" Inherits="CloudCampus.Register" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Đăng ký - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="auth-split">
    <div class="auth-aside">
        <div>
            <span class="status-pill"><span class="status-dot"></span>Tài khoản sinh viên</span>
            <h2>Khởi tạo không gian Cloud của riêng bạn</h2>
            <p>Đăng ký trong 30 giây để trải nghiệm đầy đủ VPS, Docker GPU, Snapshot, Tường lửa và Kho ứng dụng một chạm.</p>
            <ul class="auth-perks">
                <li>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Không cần thẻ tín dụng — thanh toán bằng ví nội bộ an toàn</span>
                </li>
                <li>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Áp mã <strong>SINHVIEN20</strong> hoặc <strong>GPU10</strong> giảm ngay đến 20%</span>
                </li>
                <li>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Hủy máy bất cứ lúc nào, tự động hoàn tiền phần chưa sử dụng</span>
                </li>
            </ul>
        </div>
        <div class="mono" style="font-size:12px;color:#94A3B8;margin-top:24px">
            Mật khẩu được băm PBKDF2-SHA256 kèm salt ngẫu nhiên.
        </div>
    </div>

    <div class="auth-panel">
        <span class="auth-ico" aria-hidden="true">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="20" y1="8" x2="20" y2="14"/><line x1="23" y1="11" x2="17" y2="11"/>
            </svg>
        </span>
        <h2>Đăng ký tài khoản sinh viên</h2>
        <p class="sub">Tạo tài khoản mới để thuê VPS, GPU, lưu trữ và gói API.</p>
        <asp:Label ID="lblError" runat="server" CssClass="msg-error" Visible="false" />
        <asp:Label ID="lblRef" runat="server" CssClass="msg-info" Visible="false" />
        <label>Họ và tên</label>
        <asp:TextBox ID="txtName" runat="server" placeholder="Nguyễn Văn A" />
        <label>Email</label>
        <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" placeholder="sinhvien@university.edu.vn" />
        <label>Mật khẩu (tối thiểu 8 ký tự)</label>
        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Nhập mật khẩu mạnh..." />
        <asp:Button ID="btnRegister" runat="server" Text="Tạo tài khoản" CssClass="btn btn-block" OnClick="btnRegister_Click" />
        <p class="foot">Đã có tài khoản? <a href="Login.aspx">Đăng nhập ngay</a></p>
    </div>
</div>
</asp:Content>
