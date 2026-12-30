# Kế Hoạch Hoàn Thiện Dự Án CloudCampus-ASPX

- **Repository:** https://github.com/MinhTriTM/CloudCampus-ASPX
- **Công nghệ:** ASP.NET Web Forms (.NET Framework 4.8.1) + SQL Server
- **Mục tiêu:** Hoàn tất kiểm chứng chạy thật, kiểm thử E2E nghiệp vụ/bảo mật, đồng bộ tài liệu/báo cáo ảnh thật, đóng gói nộp bài và tập duyệt vấn đáp.

---

## Giai đoạn 1 — Kiểm chứng biên dịch & Chạy thật trên Windows (Ưu tiên P0)

**Mục tiêu:** Đảm bảo 100% không lỗi biên dịch, không lỗi SQL sau đợt cập nhật 54 file gần nhất.

- [ ] **Biên dịch kiểm tra toàn bộ Web Site Project:** Chạy `aspnet_compiler.exe` để bắt sạch lỗi cú pháp `.aspx` / `.aspx.cs` / `App_Code` (đặc biệt đồng bộ `CodeFile` vs `CodeBehind`).
- [ ] **Kiểm tra Database idempotent:** Chạy `Database/CloudCampus.sql` **2 lần liên tiếp** trên SQL Server Express / LocalDB, xác nhận bảng đối chiếu cuối script báo `16/16 OK` và dữ liệu cũ không bị xóa / không lỗi `Invalid column name`.
- [ ] **Chạy thật trên IIS Express / Visual Studio:** Kiểm tra chuỗi kết nối `CloudCampusDb` trong `Web.config`, mở toàn bộ trang chính (`Default`, `Compare`, `Guide`, `Status`, `Help`, `Account/*`, `Customer/*`, `Admin/*`, `Tech/*`) xác nhận trả về **HTTP 200**, không lỗi 404 asset CSS/JS (`Content/site.css`, `Scripts/cloudcampus-ui.js`).

---

## Giai đoạn 2 — Kiểm thử E2E nghiệp vụ lõi & Bảo mật (Ưu tiên P0)

**Mục tiêu:** Chứng minh mọi cơ chế trọng tâm hoạt động chính xác như mô tả trong báo cáo.

### 2.1. Luồng tiền tệ & Transaction nguyên tử
- [ ] Thuê máy với ví mẫu `500.000 đ` + mã `SINHVIEN20` → đối chiếu `MyMachines`, `Invoices`, `Wallet`.
- [ ] Test coupon sai / hết hạn / hết lượt / sai gói → báo lỗi rõ ràng, không thuê, không trừ ví.
- [ ] Test bấm đúp / F5 form thuê, nạp, gia hạn, Docker GPU → `IdempotencyKey` chặn trừ/cộng tiền lần 2.
- [ ] Test gia hạn sớm khi ví thiếu tiền → báo lỗi nhưng **không** `Suspended` máy còn hạn.
- [ ] Test máy `Suspended` / quá hạn → chặn bấm Bật máy, bắt buộc gia hạn mới mở lại được.
- [ ] Test hủy máy (kể cả hóa đơn cũ `PeriodStart`/`PeriodEnd` NULL) → hoàn tiền đúng phần chưa dùng, hủy lần 2 không hoàn trùng.
- [ ] Test thuê & hủy **Docker GPU theo giờ**.

### 2.2. Bảo mật & Phân quyền
- [ ] Đăng nhập đủ 3 vai trò (`Admin`, `Technician`, `Customer`), thử truy cập chéo URL `/Admin/*` bằng tài khoản `Customer` → bị chặn ở server bởi `AuthHelper.RequireRole`.
- [ ] Test khóa tài khoản 15 phút sau 5 lần nhập sai mật khẩu.
- [ ] Test upload ảnh tại `Customer/Support.aspx` → chỉ cho phép `.jpg`/`.png` ≤ 2MB, đổi tên GUID.
- [ ] Test xuất CSV Admin & Customer → kiểm tra chống CSV injection (`=`, `+`, `-`, `@`) và mở tốt trên Excel (UTF-8 BOM).

### 2.3. UI/UX
- [ ] Kiểm tra chuyển đổi Dark/Light mode (`localStorage` khóa `cloudcampus-theme`).
- [ ] Kiểm tra responsive khi thu nhỏ cửa sổ (bảng Admin cuộn ngang không vỡ layout) và điều hướng bàn phím (`Tab` thấy vòng focus).

---

## Giai đoạn 3 — Rà soát Deploy, CI/CD & Đồng bộ tài liệu kỹ thuật (Ưu tiên P1)

**Mục tiêu:** Repo GitHub sạch sẽ, nhất quán, không có file cấu hình lỗi.

- [ ] Rà soát `Dockerfile`, `docker-compose.yml`, `Scripts/deploy-iis.ps1`, và `.github/workflows/ci-cd.yml` khớp với cấu trúc Web Site Project hiện tại.
- [ ] Cập nhật `README.md`: bổ sung các file mới (`PlanPricing.cs`, `Scripts/cloudcampus-ui.js`, `docs/deploy-guide.md`) vào sơ đồ kiến trúc và đánh dấu các mục Checklist đã hoàn thành.
- [ ] Kiểm tra vệ sinh repo: `Uploads/` chỉ còn `.gitkeep`, không lộ `.env` hay dữ liệu nhạy cảm.

---

## Giai đoạn 4 — Hoàn thiện Báo cáo & Slide bằng ảnh chụp thật (Ưu tiên P1)

**Mục tiêu:** Thay toàn bộ ảnh mockup bằng ảnh chụp chạy thật trên Windows.

- [ ] Chụp bộ ảnh màn hình thật: Trang chủ, Bảng giá/Thuê máy, Máy của tôi + Console/Firewall, Docker GPU, Ví & Hóa đơn, Admin Dashboard + Monitoring + AuditLogs, Dark mode.
- [ ] Chèn ảnh thật và đối chiếu số liệu trong `docs/bao-cao-do-an.md` và `docs/slide-thuyet-trinh.html`.
- [ ] Xuất báo cáo sang bản nộp chính thức (`.docx` / `.pdf`).

---

## Giai đoạn 5 — Đóng gói nộp bài & Rehearsal vấn đáp (Ưu tiên P2)

**Mục tiêu:** Demo mượt không vấp và trả lời chắc chắn mọi câu hỏi của giảng viên.

- [ ] **Kịch bản Demo live (5–7 phút):** Trang chủ & Bảng giá → Đăng nhập Customer → Thuê VPS áp mã `SINHVIEN20` → Quản lý máy / Console / Firewall / Docker GPU → Hủy máy hoàn tiền → Chuyển sang Admin xem Dashboard doanh thu ròng, Monitoring node, AuditLogs, xuất CSV.
- [ ] **Chuẩn bị vấn đáp trọng tâm:**
  - PBKDF2-SHA256 100.000 vòng + salt 16 byte + so sánh hằng thời gian.
  - SQL Transaction nguyên tử + khóa dòng chống race condition.
  - Cơ chế `IdempotencyKey` chống bấm đúp.
  - Phân định rõ phần **thật** (CSDL 16 bảng, phân quyền server-side, ví/giao dịch, kiểm tra tài nguyên node, bảo mật) vs phần **mô phỏng** (cấp VM/Docker thật, cổng thanh toán, SSH/RDP, gửi email).
- [ ] **Đóng gói & Release:** Tạo tag `v1.0.0` trên `MinhTriTM/CloudCampus-ASPX` và đóng gói file `.zip` sạch nộp bài (Source + `Database/CloudCampus.sql` + Báo cáo + Slide).
