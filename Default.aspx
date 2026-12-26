<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="CloudCampus.Default" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">CloudCampus — Nền tảng Cloud cho Sinh viên</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<section class="hero">
    <span class="pill">🎓 Ưu đãi cho sinh viên — trả bằng ví nội bộ, không cần thẻ</span>
    <h1>Hạ tầng Cloud tối ưu cho<br /><span class="grad-text">đồ án và nghiên cứu sinh viên</span></h1>
    <p class="lead">Thuê VPS làm bài tập, GPU huấn luyện AI theo giờ, lưu trữ dataset
        và gói API — khởi tạo nhanh, theo dõi máy ảo và hóa đơn ngay trên một bảng điều khiển.</p>
    <div class="actions">
        <a class="btn" href="/Customer/Plans.aspx">🚀 Khởi tạo máy ảo ngay</a>
        <a class="btn ghost" href="#bang-gia">Xem bảng giá</a>
    </div>
</section>

<section id="bang-gia">
    <div class="section-head">
        <h2>Bảng giá minh bạch cho mọi quy mô dự án</h2>
        <p>Chọn đúng tài nguyên bạn cần. Giá lấy trực tiếp từ hệ thống,
            thanh toán bằng ví sinh viên, có mã giảm giá và hóa đơn rõ ràng.</p>
    </div>

    <div class="tabs" role="tablist">
        <button type="button" class="tab active" data-filter="all">Tất cả</button>
        <button type="button" class="tab" data-filter="VPS">🖥 VPS</button>
        <button type="button" class="tab" data-filter="GPU">🎮 GPU</button>
        <button type="button" class="tab" data-filter="Storage">💾 Storage</button>
        <button type="button" class="tab" data-filter="API">🔌 API</button>
    </div>

    <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="msg-error" />
    <div class="grid" id="planGrid">
        <asp:Repeater ID="rptPlans" runat="server"><ItemTemplate>
            <div class="card plan-card<%# Container.ItemIndex == 1 ? " featured" : "" %>"
                 data-cat="<%# HttpUtility.HtmlEncode(Eval("Category")) %>">
                <%# Container.ItemIndex == 1 ? "<span class=\"flag\">Phổ biến</span>" : "" %>
                <%# SlotBadge(Container.DataItem) %>
                <span class="badge cat"><%# HttpUtility.HtmlEncode(Eval("Category")) %></span>
                <h3><%# HttpUtility.HtmlEncode(Eval("Name")) %></h3>
                <p><%# HttpUtility.HtmlEncode(Eval("Description")) %></p>
                <p class="spec"><%# SpecText(Container.DataItem) %></p>
                <p class="price"><%# PriceText(Container.DataItem) %></p>
                <p class="term-prices"><%# TermPrices(Container.DataItem) %></p>
                <a class="btn" href="/Customer/Plans.aspx">Chọn gói này</a>
            </div>
        </ItemTemplate></asp:Repeater>
    </div>
    <p class="muted" id="planEmpty" style="display:none;text-align:center">
        Chưa có gói nào trong nhóm này.</p>
</section>

<section class="features">
    <div class="feature"><span class="ico">🛡</span>
        <h3>An toàn từ gốc</h3>
        <p>Mật khẩu băm PBKDF2, truy vấn tham số hóa chống SQL Injection,
            phân quyền theo vai trò và nhật ký kiểm toán.</p></div>
    <div class="feature"><span class="ico">👛</span>
        <h3>Ví sinh viên</h3>
        <p>Nạp tiền, dùng mã giảm giá, xem hóa đơn và lịch sử giao dịch —
            không cần thẻ ngân hàng.</p></div>
    <div class="feature"><span class="ico">📊</span>
        <h3>Quản trị rõ ràng</h3>
        <p>Admin theo dõi doanh thu, node và người dùng; kỹ thuật viên xử lý
            yêu cầu hỗ trợ ngay trong hệ thống.</p></div>
</section>

<script>
(function () {
    var tabs = document.querySelectorAll('.tab[data-filter]');
    var cards = document.querySelectorAll('#planGrid .plan-card');
    var empty = document.getElementById('planEmpty');
    tabs.forEach(function (tab) {
        tab.addEventListener('click', function () {
            tabs.forEach(function (t) { t.classList.remove('active'); });
            tab.classList.add('active');
            var f = tab.getAttribute('data-filter'), shown = 0;
            cards.forEach(function (c) {
                var ok = f === 'all' || c.getAttribute('data-cat') === f;
                c.style.display = ok ? '' : 'none';
                if (ok) shown++;
            });
            empty.style.display = shown ? 'none' : '';
        });
    });
})();
</script>
</asp:Content>
