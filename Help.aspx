<%@ Page Title="Trợ giúp" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">Trợ giúp - CloudCampus</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-head-row">
    <div class="page-head">
        <h2>Trung tâm Trợ giúp &amp; FAQ</h2>
        <p>Hướng dẫn nhanh quy trình thuê máy, nạp ví, áp mã giảm giá và gửi yêu cầu hỗ trợ kỹ thuật.</p>
    </div>
    <div class="page-actions">
        <a class="btn ghost btn-sm" href="/Guide.aspx">Hướng dẫn RDP / SSH</a>
        <a class="btn btn-sm" href="/Customer/Support.aspx">Gửi Ticket hỗ trợ</a>
    </div>
</div>

<div class="grid" style="margin-bottom:32px">
    <div class="card">
        <span class="bento-kicker">Bước 01</span>
        <h3>Thuê máy ảo &amp; GPU</h3>
        <p class="muted">Đăng nhập, vào <a href="/Customer/Plans.aspx">Gói dịch vụ</a>, chọn gói VPS/GPU/Storage/API, nhập số tháng và mã giảm giá (<code>SINHVIEN20</code>, <code>GPU10</code>) rồi bấm <strong>Thuê ngay</strong>. Máy xuất hiện tức thì ở <a href="/Customer/MyMachines.aspx">Máy của tôi</a>.</p>
    </div>
    <div class="card">
        <span class="bento-kicker">Bước 02</span>
        <h3>Nạp ví &amp; Hoàn tiền</h3>
        <p class="muted">Vào <a href="/Customer/Wallet.aspx">Ví</a>, chọn mệnh giá 1 chạm hoặc nhập số tiền cần nạp (mô phỏng). Số dư dùng để thuê và gia hạn; hủy máy sẽ tự động hoàn phần thời gian chưa dùng về ví.</p>
    </div>
    <div class="card">
        <span class="bento-kicker">Bước 03</span>
        <h3>Hỗ trợ kỹ thuật</h3>
        <p class="muted">Vào <a href="/Customer/Support.aspx">Hỗ trợ</a>, mô tả sự cố và đính kèm ảnh chụp màn hình (jpg/png, tối đa 2MB). Kỹ thuật viên cập nhật tiến độ xử lý trực tiếp tại <a href="/Customer/Notifications.aspx">Thông báo</a>.</p>
    </div>
</div>

<h3>Câu hỏi thường gặp (FAQ)</h3>
<div class="instant-search-wrap">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
    <input type="text" id="faqSearch" placeholder="Tìm nhanh câu hỏi (vd: hoàn tiền, mật khẩu, giảm giá, GPU)..." autocomplete="off" />
</div>

<div id="faqList">
    <details class="card faq"><summary>CloudCampus có những loại gói nào?</summary>
    <p>VPS cho bài tập/đồ án, GPU train AI tính theo giờ, gói lưu trữ backup dataset và gói API AI. Xem bảng giá tại <a href="/Default.aspx#bang-gia">Trang chủ</a> hoặc <a href="/Compare.aspx">So sánh gói</a>.</p></details>
    <details class="card faq"><summary>Mã giảm giá dùng thế nào?</summary>
    <p>Nhập mã vào ô mã giảm giá khi thuê máy (hoặc bấm nút áp nhanh ở trang Gói dịch vụ). Mỗi mã có phần trăm giảm, số lượt dùng tối đa và ngày hết hạn; mã hết lượt hoặc hết hạn sẽ không áp dụng được.</p></details>
    <details class="card faq"><summary>Máy sắp hết hạn thì sao?</summary>
    <p>Trang Thông báo nhắc máy hết hạn trong 7 ngày. Vào chi tiết máy để gia hạn 1/3/6/12 tháng; tiền gia hạn trừ vào ví, hãy nạp đủ số dư trước.</p></details>
    <details class="card faq"><summary>Hủy máy có được hoàn tiền không?</summary>
    <p>Có. Phần thời gian chưa sử dụng được hoàn vào ví theo tỷ lệ còn lại, đồng thời tài nguyên trên node được giải phóng cho người khác thuê.</p></details>
    <details class="card faq"><summary>Quên mật khẩu thì làm sao?</summary>
    <p>Bản demo chưa gửi email đặt lại mật khẩu. Hãy liên hệ quản trị viên để được hỗ trợ, hoặc xem trang <a href="/Account/ForgotPassword.aspx">Quên mật khẩu</a>.</p></details>
    <details class="card faq"><summary>Dữ liệu của tôi có an toàn không?</summary>
    <p>Mật khẩu được băm PBKDF2 kèm salt, mọi truy vấn dùng tham số chống SQL Injection, phân quyền kiểm tra ở server theo vai trò và thao tác quan trọng được ghi nhật ký.</p></details>
</div>

<script>
(function () {
    var inp = document.getElementById('faqSearch');
    if (!inp) return;
    inp.addEventListener('input', function () {
        var q = inp.value.trim().toLowerCase();
        document.querySelectorAll('#faqList details.faq').forEach(function (d) {
            var hit = !q || d.textContent.toLowerCase().indexOf(q) !== -1;
            d.style.display = hit ? '' : 'none';
            if (q && hit) d.open = true;
            else if (!q) d.open = false;
        });
    });
})();
</script>
</asp:Content>
