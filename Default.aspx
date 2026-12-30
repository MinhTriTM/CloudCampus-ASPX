<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="CloudCampus.Default" %>
<asp:Content ID="c1" ContentPlaceHolderID="TitleContent" runat="server">CloudCampus — Nền tảng GPU Cloud &amp; VPS cho Sinh viên</asp:Content>
<asp:Content ID="c2" ContentPlaceHolderID="MainContent" runat="server">

<!-- ===== HERO 2 CỘT BẤT ĐỐI XỨNG + LIVE INTERACTIVE CONSOLE ===== -->
<section class="hero-v4">
    <div class="hero-grid">
        <div>
            <span class="pill"><span class="status-dot"></span>Hạ tầng Cloud sinh viên — Ví nội bộ 0₫ phí ẩn</span>
            <h1>GPU Cloud &amp; VPS<br /><span class="grad-text">Nhanh cho mọi đồ án</span></h1>
            <p class="lead">Thuê máy ảo VPS, container GPU huấn luyện AI theo giờ, lưu trữ NAS và gói API — khởi tạo dưới 30 giây, theo dõi tài nguyên, tường lửa và hóa đơn trên một bảng điều khiển duy nhất.</p>
            <div class="actions">
                <a class="btn" href="/Customer/Plans.aspx">
                    Khởi tạo máy ảo ngay
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/></svg>
                </a>
                <a class="btn ghost" href="#bang-gia">Xem bảng giá</a>
                <a class="btn secondary" href="/Account/Login.aspx">Dùng thử Demo 500K</a>
            </div>
            <div class="hero-checks">
                <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>PBKDF2 100.000 vòng</span>
                <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>SQL Transaction nguyên tử</span>
                <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>Hoàn tiền phần chưa dùng</span>
            </div>
        </div>

        <div class="hero-console" aria-label="Bảng điều khiển mẫu CloudCampus">
            <div class="hero-console-bar">
                <div class="hero-console-dots">
                    <span class="t-dot r"></span><span class="t-dot y"></span><span class="t-dot g"></span>
                </div>
                <div class="hero-console-tabs" role="tablist">
                    <button type="button" class="hc-tab active" data-hc="gpu">GPU PyTorch</button>
                    <button type="button" class="hc-tab" data-hc="vps">VPS Ubuntu</button>
                    <button type="button" class="hc-tab" data-hc="ollama">Docker LLM</button>
                </div>
            </div>
            <div class="hero-console-body" id="hcBody">
                <div><span class="t-dim">$</span> <span class="t-cmd">cc deploy --image pytorch-2.5-cuda12 --plan gpu-t4 --coupon GPU10</span></div>
                <div><span class="t-ok">✓</span> Khớp tài nguyên Node <b>HN-GPU-01</b> (1x NVIDIA T4 16GB VRAM)</div>
                <div><span class="t-ok">✓</span> Khấu trừ ví sinh viên &amp; sinh khóa Idempotency thành công</div>
                <div><span class="t-ok">✓</span> Sẵn sàng kết nối: <span class="t-cmd">ssh student@10.24.0.18</span> · JupyterLab :8888</div>
                <div><span class="t-warn">⚡</span> Trạng thái: <b>RUNNING</b> · Firewall + Snapshot tự động đã bật</div>
            </div>
            <div class="hero-console-metrics">
                <div class="hcm-item">
                    <span>GPU VRAM</span>
                    <strong id="hcM1">12.4 / 16 GB</strong>
                    <div class="hcm-bar"><i id="hcB1" style="width:77%"></i></div>
                </div>
                <div class="hcm-item">
                    <span>CPU Node</span>
                    <strong id="hcM2">4 vCPU · 38%</strong>
                    <div class="hcm-bar"><i id="hcB2" style="width:38%"></i></div>
                </div>
                <div class="hcm-item">
                    <span>Độ trễ cụm</span>
                    <strong id="hcM3">4.2 ms · HN</strong>
                    <div class="hcm-bar"><i id="hcB3" style="width:18%"></i></div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- ===== TRUST METRICS BAR ===== -->
<section class="trust-strip" aria-label="Chỉ số nền tảng">
    <div class="trust-item">
        <span class="trust-ico"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/></svg></span>
        <div><strong>99.9%</strong><span>Uptime cụm Node</span></div>
    </div>
    <div class="trust-item">
        <span class="trust-ico"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg></span>
        <div><strong>&lt; 30s</strong><span>Cấp phát máy tự động</span></div>
    </div>
    <div class="trust-item">
        <span class="trust-ico"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1"><ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/></svg></span>
        <div><strong>16 Bảng</strong><span>CSDL chuẩn hóa chặt</span></div>
    </div>
    <div class="trust-item">
        <span class="trust-ico"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1"><rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg></span>
        <div><strong>0 đ</strong><span>Phí ẩn · Không cần thẻ</span></div>
    </div>
</section>

<!-- ===== BENTO GRID 12 CỘT (1 LEAD INTERACTIVE ESTIMATOR + 4 SUPPORTING TILES) ===== -->
<section class="bento-section" aria-label="Điểm nổi bật kiến trúc CloudCampus">
    <div class="section-head">
        <h2>Trải nghiệm hạ tầng Cloud toàn diện trong một bảng điều khiển</h2>
        <p>Ước tính chi phí tức thì, chọn stack AI một chạm và giám sát toàn bộ tài nguyên ngay trên trình duyệt.</p>
    </div>

    <div class="bento-grid">
        <!-- Lead Tile (7 cột x 2 hàng): Bộ Ước Tính Chi Phí Tương Tác -->
        <div class="bento-tile bento-lead">
            <div>
                <span class="bento-kicker">Ước tính chi phí tức thì</span>
                <h3>Tính thử chi phí đồ án &amp; mã ưu đãi sinh viên</h3>
                <p class="muted" style="margin:0">Chọn cấu hình mẫu, thời gian sử dụng và thử áp mã giảm giá <code>SINHVIEN20</code> hoặc <code>GPU10</code> để biết chi phí dự kiến trước khi nạp ví.</p>

                <div class="est-controls">
                    <div>
                        <label for="estPlan">Cấu hình dịch vụ</label>
                        <select id="estPlan">
                            <option value="99000|month">VPS Sinh viên (2 vCPU · 4GB RAM · 40GB SSD)</option>
                            <option value="249000|month">VPS Đồ án Pro (4 vCPU · 8GB RAM · 80GB SSD)</option>
                            <option value="12000|hour">GPU AI T4 16GB (Tính theo giờ)</option>
                            <option value="28000|hour">GPU AI RTX/A100 Lab (Tính theo giờ)</option>
                            <option value="59000|month">Storage NAS Dataset (200GB bền vững)</option>
                        </select>
                    </div>
                    <div>
                        <label for="estTerm">Kỳ hạn / Thời lượng</label>
                        <select id="estTerm">
                            <option value="1|0">1 tháng (hoặc 10 giờ GPU)</option>
                            <option value="3|5">3 tháng (Giảm 5% kỳ hạn)</option>
                            <option value="6|10">6 tháng (Giảm 10% kỳ hạn)</option>
                            <option value="12|20">12 tháng (Giảm 20% kỳ hạn)</option>
                        </select>
                    </div>
                </div>

                <div class="est-coupons" aria-label="Chọn nhanh mã giảm giá">
                    <button type="button" class="coupon-pill active" data-disc="0">Không dùng mã</button>
                    <button type="button" class="coupon-pill" data-disc="20">SINHVIEN20 (-20%)</button>
                    <button type="button" class="coupon-pill" data-disc="10">GPU10 (-10%)</button>
                </div>
            </div>

            <div class="est-result">
                <div>
                    <small id="estNote">Tổng ước tính sau ưu đãi kỳ hạn &amp; mã giảm giá</small>
                    <div class="est-price" id="estTotal">99.000 đ</div>
                </div>
                <a class="btn" href="/Customer/Plans.aspx">Thuê ngay với giá này</a>
            </div>
        </div>

        <!-- Supporting Tile 1 -->
        <div class="bento-tile bento-sm">
            <span class="bento-kicker">1-Click AI &amp; Dev Stack</span>
            <h3>Cài đặt môi trường trong 1 chạm</h3>
            <p class="muted" style="margin:0">Tích hợp sẵn kho ứng dụng và Docker GPU cho nghiên cứu AI, web và tự động hóa workflow.</p>
            <div class="stack-pills">
                <span>PyTorch CUDA</span>
                <span>JupyterLab</span>
                <span>Ollama LLM</span>
                <span>TensorFlow</span>
                <span>WordPress</span>
                <span>n8n</span>
                <span>MySQL &amp; Redis</span>
            </div>
        </div>

        <!-- Supporting Tile 2 -->
        <div class="bento-tile bento-sm">
            <span class="bento-kicker">Ví nguyên tử &amp; Bảo mật</span>
            <h3>An toàn dữ liệu &amp; Giao dịch</h3>
            <p class="muted" style="margin:0 0 12px">Mọi lệnh trừ ví, gia hạn, hoàn tiền chạy trong SQL Transaction nguyên tử kèm khóa chống bấm đúp Idempotency.</p>
            <div class="spec-chips">
                <span>PBKDF2 100k</span>
                <span>Firewall theo VM</span>
                <span>Snapshot</span>
                <span>AuditLog 100%</span>
            </div>
        </div>
    </div>
</section>

<!-- ===== BẢNG GIÁ LẤY TRỰC TIẾP TỪ CSDL ===== -->
<section id="bang-gia">
    <div class="section-head">
        <h2>Bảng giá minh bạch cho mọi quy mô dự án</h2>
        <p>Dữ liệu gói dịch vụ lấy trực tiếp từ SQL Server. Hỗ trợ giảm giá kỳ hạn 3/6/12 tháng, mã khuyến mãi và hoàn tiền phần chưa dùng.</p>
    </div>

    <div class="tabs-wrap">
        <div class="tabs" role="tablist">
            <button type="button" class="tab active" data-filter="all">Tất cả gói</button>
            <button type="button" class="tab" data-filter="VPS">VPS</button>
            <button type="button" class="tab" data-filter="GPU">GPU AI</button>
            <button type="button" class="tab" data-filter="Storage">Storage</button>
            <button type="button" class="tab" data-filter="API">API</button>
        </div>
    </div>

    <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="msg-error" />
    <div class="grid" id="planGrid">
        <asp:Repeater ID="rptPlans" runat="server"><ItemTemplate>
            <div class="card plan-card<%# Container.ItemIndex == 1 ? " featured" : "" %>"
                 data-cat="<%# HttpUtility.HtmlEncode(Eval("Category")) %>">
                <%# Container.ItemIndex == 1 ? "<span class=\"flag\">Phổ biến nhất</span>" : "" %>
                <div class="plan-top">
                    <span class="badge cat"><%# HttpUtility.HtmlEncode(Eval("Category")) %></span>
                    <%# SlotBadge(Container.DataItem) %>
                </div>
                <h3><%# HttpUtility.HtmlEncode(Eval("Name")) %></h3>
                <p><%# HttpUtility.HtmlEncode(Eval("Description")) %></p>
                <p class="spec"><%# SpecText(Container.DataItem) %></p>
                <p class="price"><%# PriceText(Container.DataItem) %></p>
                <p class="term-prices"><%# TermPrices(Container.DataItem) %></p>
                <a class="btn" href="/Customer/Plans.aspx">Chọn gói này</a>
            </div>
        </ItemTemplate></asp:Repeater>
    </div>
    <p class="muted" id="planEmpty" style="display:none;text-align:center;padding:24px 0">
        Chưa có gói nào trong nhóm này.</p>
</section>

<!-- ===== 4 TRỤ CỘT KỸ THUẬT ===== -->
<section class="features">
    <div class="feature">
        <span class="ico" aria-hidden="true">
            <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
        </span>
        <h3>An toàn từ gốc</h3>
        <p>Mật khẩu băm PBKDF2-SHA256 100.000 vòng, 100% truy vấn tham số hóa chống SQL Injection, phân quyền server-side và nhật ký kiểm toán.</p>
    </div>
    <div class="feature">
        <span class="ico" aria-hidden="true">
            <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg>
        </span>
        <h3>Ví sinh viên nguyên tử</h3>
        <p>Nạp ví, áp mã giảm giá, gia hạn và hoàn tiền theo kỳ trong một SQL Transaction nguyên tử — chống bấm đúp với khóa Idempotency.</p>
    </div>
    <div class="feature">
        <span class="ico" aria-hidden="true">
            <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6"/><path d="M9 1v3M15 1v3M9 20v3M15 20v3M20 9h3M20 14h3M1 9h3M1 14h3"/></svg>
        </span>
        <h3>Docker GPU &amp; Ứng dụng 1 chạm</h3>
        <p>Khởi chạy nhanh PyTorch, TensorFlow, JupyterLab, Ollama, WordPress, n8n kèm tường lửa theo máy và ảnh chụp Snapshot.</p>
    </div>
    <div class="feature">
        <span class="ico" aria-hidden="true">
            <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>
        </span>
        <h3>Giám sát &amp; Quản trị rõ ràng</h3>
        <p>Admin theo dõi doanh thu ròng, tải CPU/RAM/SSD/GPU từng Node, xuất CSV chuẩn UTF-8; kỹ thuật viên xử lý ticket ngay trên hệ thống.</p>
    </div>
</section>

<!-- ===== CTA BANNER ===== -->
<section class="cta-banner">
    <h2>Sẵn sàng triển khai đồ án của bạn?</h2>
    <p>Đăng nhập ngay bằng tài khoản demo có sẵn 500.000 đ trong ví hoặc so sánh cấu hình để chọn máy phù hợp nhất.</p>
    <div class="cta-actions">
        <a class="btn-white" href="/Account/Login.aspx">Đăng nhập trải nghiệm ngay</a>
        <a class="btn-outline-light" href="/Compare.aspx">So sánh chi tiết các gói</a>
    </div>
</section>

<script>
(function () {
    // 1. Lọc bảng giá theo danh mục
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
            if (empty) empty.style.display = shown ? 'none' : '';
        });
    });

    // 2. Interactive Hero Console Switcher
    var presets = {
        gpu: {
            lines: [
                '<span class="t-dim">$</span> <span class="t-cmd">cc deploy --image pytorch-2.5-cuda12 --plan gpu-t4 --coupon GPU10</span>',
                '<span class="t-ok">✓</span> Khớp tài nguyên Node <b>HN-GPU-01</b> (1x NVIDIA T4 16GB VRAM)',
                '<span class="t-ok">✓</span> Khấu trừ ví sinh viên &amp; sinh khóa Idempotency thành công',
                '<span class="t-ok">✓</span> Sẵn sàng kết nối: <span class="t-cmd">ssh student@10.24.0.18</span> · JupyterLab :8888',
                '<span class="t-warn">⚡</span> Trạng thái: <b>RUNNING</b> · Firewall + Snapshot tự động đã bật'
            ],
            m1: ['12.4 / 16 GB', 77], m2: ['4 vCPU · 38%', 38], m3: ['4.2 ms · HN', 18]
        },
        vps: {
            lines: [
                '<span class="t-dim">$</span> <span class="t-cmd">cc vm create --os ubuntu-24.04 --plan vps-pro --months 3 --coupon SINHVIEN20</span>',
                '<span class="t-ok">✓</span> Cấp phát IP tĩnh <b>10.24.1.42</b> tại cụm <b>HCM-VPS-02</b>',
                '<span class="t-ok">✓</span> Gắn ổ NAS bền vững tại <b>/mnt/nas</b> (tách khỏi vòng đời VM)',
                '<span class="t-ok">✓</span> Mở cổng tường lửa: 22 (SSH), 80 (HTTP), 443 (HTTPS)',
                '<span class="t-warn">⚡</span> Trạng thái: <b>RUNNING</b> · Sẵn sàng triển khai web/API'
            ],
            m1: ['0 GB (CPU)', 10], m2: ['4 vCPU · 22%', 22], m3: ['3.1 ms · HCM', 14]
        },
        ollama: {
            lines: [
                '<span class="t-dim">$</span> <span class="t-cmd">cc docker-gpu run --image ollama-llama3 --hours 4</span>',
                '<span class="t-ok">✓</span> Nạp mô hình <b>Llama-3.1-8B-Instruct</b> vào VRAM GPU thành công',
                '<span class="t-ok">✓</span> Sinh API Key cục bộ &amp; ghi nhật ký kiểm toán AuditLog',
                '<span class="t-ok">✓</span> Endpoint sẵn sàng: <span class="t-cmd">https://api.cloudcampus.local/v1/chat</span>',
                '<span class="t-warn">⚡</span> Tốc độ suy luận: <b>94 tokens/giây</b> · Thời lượng còn 3h 59m'
            ],
            m1: ['14.8 / 16 GB', 92], m2: ['6 vCPU · 51%', 51], m3: ['5.0 ms · GPU', 22]
        }
    };
    var hcTabs = document.querySelectorAll('.hc-tab');
    var hcBody = document.getElementById('hcBody');
    hcTabs.forEach(function (btn) {
        btn.addEventListener('click', function () {
            hcTabs.forEach(function (b) { b.classList.remove('active'); });
            btn.classList.add('active');
            var p = presets[btn.getAttribute('data-hc')];
            if (!p || !hcBody) return;
            hcBody.innerHTML = p.lines.map(function (l) { return '<div>' + l + '</div>'; }).join('');
            document.getElementById('hcM1').textContent = p.m1[0];
            document.getElementById('hcB1').style.width = p.m1[1] + '%';
            document.getElementById('hcM2').textContent = p.m2[0];
            document.getElementById('hcB2').style.width = p.m2[1] + '%';
            document.getElementById('hcM3').textContent = p.m3[0];
            document.getElementById('hcB3').style.width = p.m3[1] + '%';
        });
    });

    // 3. Interactive Cost Estimator (Bento Lead Tile)
    var selPlan = document.getElementById('estPlan');
    var selTerm = document.getElementById('estTerm');
    var couponBtns = document.querySelectorAll('.coupon-pill');
    var outTotal = document.getElementById('estTotal');
    var outNote = document.getElementById('estNote');
    var couponPct = 0;

    function recalc() {
        if (!selPlan || !selTerm || !outTotal) return;
        var pParts = selPlan.value.split('|');
        var base = parseInt(pParts[0], 10);
        var unit = pParts[1];
        var tParts = selTerm.value.split('|');
        var mult = parseInt(tParts[0], 10);
        var termDisc = parseInt(tParts[1], 10);

        var raw, label;
        if (unit === 'hour') {
            var hours = mult * 10;
            raw = base * hours;
            label = hours + ' giờ GPU · mã giảm ' + couponPct + '%';
        } else {
            raw = base * mult * (1 - termDisc / 100);
            label = mult + ' tháng (giảm kỳ ' + termDisc + '% + mã ' + couponPct + '%)';
        }
        var finalVal = Math.round(raw * (1 - couponPct / 100));
        outTotal.textContent = finalVal.toLocaleString('vi-VN') + ' đ';
        if (outNote) outNote.textContent = label;
    }

    if (selPlan) selPlan.addEventListener('change', recalc);
    if (selTerm) selTerm.addEventListener('change', recalc);
    couponBtns.forEach(function (b) {
        b.addEventListener('click', function () {
            couponBtns.forEach(function (x) { x.classList.remove('active'); });
            b.classList.add('active');
            couponPct = parseInt(b.getAttribute('data-disc'), 10) || 0;
            recalc();
        });
    });
    recalc();
})();
</script>
</asp:Content>
