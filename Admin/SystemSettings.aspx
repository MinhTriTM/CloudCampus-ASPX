<%@ Page Title="Cài đặt hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="SystemSettings.aspx.cs" Inherits="CloudCampus.AdminSystemSettings" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Cài đặt hệ thống - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<nav class="subnav" aria-label="Điều hướng quản trị"><a href="Dashboard.aspx">Tổng quan</a><a href="Plans.aspx">Gói</a><a href="Nodes.aspx">Node</a><a href="Users.aspx">Người dùng</a><a href="Coupons.aspx">Mã giảm giá</a><a href="Reports.aspx">Báo cáo</a><a href="Monitoring.aspx">Giám sát</a><a href="SystemSettings.aspx" class="active">Cài đặt hệ thống</a></nav>
<div class="page-head"><h2>Cài đặt hệ thống</h2>
<p>Bật/tắt thông báo bảo trì, mức giảm giá theo kỳ thuê và thưởng giới thiệu.
Giá trị hiện tại được nạp từ bảng Settings; chưa có dòng nào thì dùng mặc định
(bảo trì tắt, giảm kỳ 5/10/15%, thưởng giới thiệu 20.000 đ/người).</p></div>
<asp:Label ID="lblMsg" runat="server" Visible="false" />

<div class="warn-box"><strong>Phạm vi hiệu lực thật (cài đặt mô phỏng cho demo):</strong>
bảo trì chỉ hiện banner thông báo trên trang <strong>Status.aspx</strong>, không khóa
đăng nhập hay thuê máy; % giảm kỳ áp vào hiển thị giá theo kỳ ở thẻ gói
(PlanPricing); thưởng giới thiệu áp vào con số mô phỏng ở trang Referral,
chưa cộng tiền thật vào ví.</div>

<div class="card form-card" style="margin-bottom:18px">
    <h3>Giao diện hiển thị</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <button type="button" class="btn secondary btn-sm" data-theme-choice="light" onclick="ccSetTheme('light')">Sáng</button>
        <button type="button" class="btn secondary btn-sm" data-theme-choice="dark" onclick="ccSetTheme('dark')">Tối</button>
    </div>
</div>

<div class="card form-card" style="margin-bottom:18px">
    <h3>Tài khoản</h3>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:8px">
        <a class="btn secondary btn-sm" href="/Account/ChangePassword.aspx">Đổi mật khẩu</a>
        <asp:Button ID="btnLogout" runat="server" Text="Đăng xuất" CssClass="btn ghost btn-sm" OnClick="btnLogout_Click" CausesValidation="false" />
    </div>
</div>

<div class="card form-card"><h3>Cài đặt</h3>
<label><asp:CheckBox ID="chkMaintenance" runat="server" />
 Bật bảo trì (hiện banner trên Status.aspx)</label>
<label>Nội dung thông báo bảo trì (tối đa 300 ký tự)</label>
<asp:TextBox ID="txtMaintenanceMessage" runat="server" MaxLength="300"
 TextMode="MultiLine" Rows="3" />
<p class="muted">Bật bảo trì mà để trống nội dung thì hệ thống dùng thông báo mặc định.</p>
<label>Giảm kỳ 3 tháng (% — số nguyên 0–90)</label>
<asp:TextBox ID="txtDiscount3" runat="server" MaxLength="3" />
<label>Giảm kỳ 6 tháng (% — số nguyên 0–90, không nhỏ hơn kỳ 3 tháng)</label>
<asp:TextBox ID="txtDiscount6" runat="server" MaxLength="3" />
<label>Giảm kỳ 12 tháng (% — số nguyên 0–90, không nhỏ hơn kỳ 6 tháng)</label>
<asp:TextBox ID="txtDiscount12" runat="server" MaxLength="3" />
<label>Thưởng giới thiệu (đ/người — số nguyên 0–10.000.000)</label>
<asp:TextBox ID="txtReferralReward" runat="server" MaxLength="10" />
<asp:Button ID="btnSave" runat="server" Text="Lưu cài đặt" CssClass="btn"
 OnClick="btnSave_Click" /></div>

<h3>Hiệu lực của từng cài đặt</h3>
<div class="table-wrap"><table class="data">
<tr><th>Cài đặt</th><th>Mặc định</th><th>Hiệu lực thật</th></tr>
<tr><td>Bảo trì + nội dung thông báo</td><td>Tắt</td>
<td>Chỉ hiện banner trên Status.aspx; không khóa đăng nhập, không chặn thuê máy.</td></tr>
<tr><td>Giảm kỳ 3 / 6 / 12 tháng</td><td>5% / 10% / 15%</td>
<td>Áp vào hiển thị giá theo kỳ ở thẻ gói (PlanPricing); kỳ dài hơn không được giảm ít hơn kỳ ngắn hơn.</td></tr>
<tr><td>Thưởng giới thiệu</td><td>20.000 đ/người</td>
<td>Áp vào con số mô phỏng ở trang Referral; chưa cộng tiền thật vào ví người giới thiệu.</td></tr>
</table></div>
<p class="muted">Đây là cài đặt mô phỏng phục vụ demo: thay đổi có hiệu lực ngay ở
các trang nêu trên sau khi lưu, nhưng không thay đổi nghiệp vụ thanh toán thật.</p>
</asp:Content>
