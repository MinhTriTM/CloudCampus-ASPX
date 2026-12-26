<%@ Page Title="Trợ giúp" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Trợ giúp - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head"><h2>Trợ giúp &amp; câu hỏi thường gặp</h2>
<p>Hướng dẫn thuê máy, nạp ví và gửi yêu cầu hỗ trợ trên CloudCampus.</p></div>

<div class="grid">
<div class="card"><h3>1. Thuê máy</h3>
<p>Đăng nhập, vào <a href="/Customer/Plans.aspx">Gói dịch vụ</a>, chọn gói VPS/GPU/Storage/API,
nhập số tháng và mã giảm giá nếu có rồi bấm <strong>Thuê ngay</strong>. Hệ thống kiểm tra
tài nguyên node trống và trừ tiền vào ví; máy xuất hiện ở
<a href="/Customer/MyMachines.aspx">Máy của tôi</a>.</p></div>
<div class="card"><h3>2. Nạp ví</h3>
<p>Vào <a href="/Customer/Wallet.aspx">Ví</a>, nhập số tiền và bấm <strong>Nạp tiền</strong>
(bản demo là nạp mô phỏng, không qua cổng thanh toán thật). Số dư dùng để thuê và gia hạn máy;
hủy máy được hoàn phần thời gian chưa dùng vào ví.</p></div>
<div class="card"><h3>3. Gửi hỗ trợ</h3>
<p>Vào <a href="/Customer/Support.aspx">Hỗ trợ</a>, mô tả vấn đề và đính kèm ảnh chụp màn hình
(jpg/png, tối đa 2MB) nếu cần. Kỹ thuật viên tiếp nhận sẽ cập nhật trạng thái ticket;
bạn xem thông báo tại <a href="/Customer/Notifications.aspx">Thông báo</a>.</p></div>
</div>

<h3>Câu hỏi thường gặp</h3>
<details class="card faq"><summary>CloudCampus có những loại gói nào?</summary>
<p>VPS cho bài tập/đồ án, GPU train AI tính theo giờ, gói lưu trữ backup dataset và gói API AI.
Xem bảng giá tại <a href="/Default.aspx#bang-gia">Trang chủ</a> hoặc
<a href="/Compare.aspx">So sánh gói</a>.</p></details>
<details class="card faq"><summary>Mã giảm giá dùng thế nào?</summary>
<p>Nhập mã vào ô mã giảm giá khi thuê máy. Mỗi mã có phần trăm giảm, số lượt dùng tối đa
và ngày hết hạn; mã hết lượt hoặc hết hạn sẽ không áp dụng được.</p></details>
<details class="card faq"><summary>Máy sắp hết hạn thì sao?</summary>
<p>Trang Thông báo nhắc máy hết hạn trong 7 ngày. Vào chi tiết máy để gia hạn 1/3/6/12 tháng;
tiền gia hạn trừ vào ví, hãy nạp đủ số dư trước.</p></details>
<details class="card faq"><summary>Hủy máy có được hoàn tiền không?</summary>
<p>Có. Phần thời gian chưa sử dụng được hoàn vào ví theo tỷ lệ còn lại,
đồng thời tài nguyên trên node được giải phóng cho người khác thuê.</p></details>
<details class="card faq"><summary>Quên mật khẩu thì làm sao?</summary>
<p>Bản demo chưa gửi email đặt lại mật khẩu. Hãy liên hệ quản trị viên để được hỗ trợ,
hoặc xem trang <a href="/Account/ForgotPassword.aspx">Quên mật khẩu</a>.</p></details>
<details class="card faq"><summary>Dữ liệu của tôi có an toàn không?</summary>
<p>Mật khẩu được băm PBKDF2 kèm salt, mọi truy vấn dùng tham số chống SQL Injection,
phân quyền kiểm tra ở server theo vai trò và thao tác quan trọng được ghi nhật ký.</p></details>
</asp:Content>
