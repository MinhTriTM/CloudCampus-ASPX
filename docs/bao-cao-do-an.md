# BÁO CÁO ĐỒ ÁN — CloudCampus: Nền tảng bán/thuê cloud cho sinh viên

**Môn học:** Lập trình Web ASP.NET (Web Forms, .NET Framework 4.8.1) + SQL Server
**Repo:** https://github.com/MinhTriTM/CloudCampus-ASPX
**Thiết kế giao diện:** Google Stitch, 29 màn hình + design system (`docs/stitch/`)

> **Lưu ý trung thực học thuật:** CloudCampus là đồ án mô phỏng nghiệp vụ
> cloud. Cấp máy ảo, nạp tiền, console, snapshot, cài ứng dụng, thưởng giới
> thiệu và uptime đều là **mô phỏng** trên database, không tạo VM thật,
> không kết nối cổng thanh toán thật. Mọi giới hạn được ghi rõ ở Chương 8.

---

## Chương 1. Giới thiệu đề tài

Sinh viên công nghệ thông tin thường cần máy chủ để làm bài tập, GPU để
train mô hình AI, dung lượng lưu dataset và API để thử nghiệm, nhưng máy cá
nhân yếu, thuê cloud thương mại lại cần thẻ ngân hàng, giá khó đoán và giao
diện phức tạp. CloudCampus giải quyết bài toán này bằng một nền tảng web
tiếng Việt, trả bằng ví nội bộ, gói dịch vụ rõ ràng theo nhu cầu học tập:

- **VPS** làm bài tập/lập trình web;
- **GPU theo giờ** train AI (hiển thị cả giá/giờ và giá/tháng);
- **Lưu trữ** dataset;
- **Gói API** cho ứng dụng của sinh viên.

Mục tiêu đồ án: xây dựng hệ thống web hoàn chỉnh gồm đăng ký/đăng nhập,
phân quyền ba vai trò, quản lý gói dịch vụ, cấp phát máy có kiểm tra tài
nguyên, ví điện tử nội bộ, hóa đơn, mã giảm giá, hỗ trợ kỹ thuật, quản trị
và giám sát — đồng thời áp dụng các biện pháp bảo mật web cơ bản (chống SQL
Injection, XSS, băm mật khẩu, nhật ký kiểm toán).

## Chương 2. Khảo sát hệ thống tương tự — EZYCLOUDX

Nhóm khảo sát console thuê GPU theo giờ của EZYCLOUDX
(https://www.ezycloudx.com/console/gpu-vm, chỉ đọc, ngày 27/12/2026; chi
tiết ở `docs/nghien-cuu-ezycloudx.md`):

- **Ví trả trước Computing Point** (1 CP = 1 VNĐ), nạp mệnh giá sẵn qua QR
  ngân hàng/ví điện tử, mã giảm giá, hóa đơn VAT, lịch sử giao dịch.
- **Thẻ gói minh bạch:** trạng thái Còn slot/Hết slot, vị trí máy chủ
  (vn-01…vn-04), thẻ NAS, giá Giờ/Ngày/Tuần/Tháng kèm % giảm, cấu hình
  CPU/RAM/CUDA cores/SSD/mạng, hệ điều hành; bộ lọc theo vị trí/NAS/GPU.
  Tại thời điểm khảo sát có 34 gói, 10 gói còn slot; giá từ 6.000 đ/giờ
  (RTX 4060 Ti 16GB) đến 25.000 đ/giờ (RTX 5090 32GB).
- **Giá kỳ dài giảm sâu** (tháng giảm khoảng 41–55% so với nhân giá giờ),
  thuê theo Giờ/Ngày/Tuần/Tháng.
- **Cảnh báo vận hành rõ ràng:** tự động gia hạn trừ ví tới khi xóa máy,
  không hoàn thời gian chưa dùng, xóa máy mất dữ liệu vĩnh viễn.
- **Kết nối máy** Windows qua RDP, NAS lưu trữ bền vững mount ổ Z:
  (Windows) hoặc `/mnt/nas` (Linux); gói định vị theo mục đích
  (RENDER-AI, DEV-AI, gaming).

**Bài học áp dụng vào CloudCampus:** badge Còn/Hết slot suy ra từ tài
nguyên node trống; giá theo kỳ 1/3/6/12 tháng kèm % giảm; nạp ví mệnh giá
sẵn; cảnh báo tự gia hạn/xóa dữ liệu; trang hướng dẫn kết nối RDP/SSH/NAS;
trang trạng thái dịch vụ công khai.

## Chương 3. Phân tích yêu cầu

### 3.1. Tác nhân (actor)

| Tác nhân | Mô tả |
|---|---|
| Khách (Guest) | Xem trang chủ, bảng giá, so sánh gói, hướng dẫn, trạng thái hệ thống |
| Customer (sinh viên) | Thuê máy, quản lý máy/ví/hóa đơn/API key/snapshot, hỗ trợ, giới thiệu |
| Technician (kỹ thuật viên) | Xem node, xử lý ticket hỗ trợ |
| Admin (quản trị) | CRUD gói/node/mã giảm giá, người dùng, báo cáo, xuất CSV, giám sát, audit log |

### 3.2. Yêu cầu chức năng chính

1. Đăng ký (nhận mã giới thiệu `?ref=`), đăng nhập có khóa tạm thời,
   đổi mật khẩu, hồ sơ cá nhân.
2. Xem/tìm/lọc gói dịch vụ, so sánh gói, thuê máy bằng ví + mã giảm giá.
3. Quản lý máy: chi tiết, bật/tắt, gia hạn, hủy/hoàn tiền, console mô
   phỏng, snapshot mô phỏng, cài ứng dụng một chạm (Marketplace).
4. Ví nội bộ: nạp mô phỏng mệnh giá sẵn, lịch sử giao dịch, hóa đơn.
5. API Key: tạo/thu hồi, hiển thị một lần, chỉ lưu hash.
6. Hỗ trợ: tạo ticket, đính kèm ảnh; kỹ thuật viên xử lý.
7. Thông báo, giới thiệu bạn bè, trang hướng dẫn và trạng thái công khai.
8. Admin: dashboard doanh thu, CRUD trực tiếp trên GridView, quản lý người
   dùng, báo cáo, xuất CSV, giám sát node/cảnh báo, nhật ký kiểm toán.

### 3.3. Yêu cầu phi chức năng

- Bảo mật: chống SQL Injection/XSS/CSV injection, băm mật khẩu PBKDF2,
  phân quyền server-side, audit log.
- Nhất quán dữ liệu: transaction + khóa dòng khi trừ ví/cấp máy, ràng buộc
  CHECK/khóa ngoại ở database.
- Giao diện: tiếng Việt, responsive, chế độ sáng/tối, không phụ thuộc CDN.
- Trung thực mô phỏng: mọi chức năng mô phỏng ghi rõ trên giao diện/tài liệu.

## Chương 4. Thiết kế cơ sở dữ liệu

Database `CloudCampus` (script `Database/CloudCampus.sql`) gồm **18 bảng**:

| Bảng | Vai trò | Quan hệ chính |
|---|---|---|
| Roles | Vai trò Admin/Technician/Customer | 1—n Users |
| Users | Tài khoản, hash mật khẩu, khóa đăng nhập, người giới thiệu | RoleId → Roles; ReferredByUserId → Users |
| ApiKeys | API key (chỉ lưu SHA-256 hash + prefix) | UserId → Users |
| Plans | Gói VPS/GPU/Storage/API, cấu hình, giá giờ/tháng | 1—n VirtualMachines, Coupons |
| Nodes | Máy chủ vật lý mô phỏng, tài nguyên tổng/đã dùng | 1—n VirtualMachines |
| Wallets | Ví nội bộ, số dư không âm | UserId → Users (UNIQUE, 1—1) |
| VirtualMachines | Máy đã thuê, trạng thái Running/Stopped/Suspended/Cancelled | UserId, PlanId, NodeId |
| Snapshots | Ảnh chụp máy (siêu dữ liệu mô phỏng) | VmId → VirtualMachines |
| Transactions | Mọi biến động ví | UserId → Users |
| Invoices | Hóa đơn thuê/gia hạn, % giảm, trạng thái | UserId, VmId (nullable) |
| Coupons | Mã giảm giá, hạn dùng, giới hạn lượt/gói | PlanId → Plans (nullable) |
| UsageLogs | Nhật ký sử dụng CPU/RAM theo máy | VmId → VirtualMachines |
| SupportTickets | Ticket hỗ trợ, trạng thái, người xử lý | UserId, VmId, AssignedTo → Users |
| AuditLogs | Nhật ký kiểm toán kèm IP | UserId → Users (nullable) |
| FirewallRules | Quy tắc tường lửa mô phỏng theo máy | VmId → VirtualMachines |
| Settings | Cấu hình hệ thống (khóa–giá trị) | — |
| ChatThreads | Phiên chat hỗ trợ, người được giao, trạng thái | UserId, AssignedTo → Users |
| ChatMessages | Tin nhắn trong phiên chat hỗ trợ | ThreadId → ChatThreads, SenderId → Users |

Ràng buộc tiêu biểu: tài nguyên đã dùng không vượt tổng
(`CpuUsed <= CpuTotal`…), số dư ví `>= 0`, danh mục gói và trạng thái
máy/ticket/hóa đơn theo danh sách CHECK, % giảm 0–100, dung lượng snapshot
`> 0`. Script kèm dữ liệu mẫu (3 vai trò, tài khoản demo, gói, node, mã
giảm giá) và migration cho database cũ (cột `Users.Phone`,
`Users.ReferredByUserId`, bảng `ApiKeys`, `Snapshots`) ghi trong README.

## Chương 5. Kiến trúc hệ thống

```
Trình duyệt
   │  ASP.NET Web Forms (.NET Framework 4.8.1), Web Site Project
   ├─ Site.Master + Content/site.css   (layout, theme sáng/tối, responsive)
   ├─ Account/   Đăng nhập/đăng ký/đổi mật khẩu
   ├─ Customer/  Gói, máy, console, snapshot, marketplace, ví, hóa đơn,
   │             API key, thông báo, giới thiệu, hồ sơ, hỗ trợ
   ├─ Admin/     Dashboard, CRUD GridView, người dùng, báo cáo, CSV,
   │             giám sát, audit log
   ├─ Tech/      Node, ticket
   ├─ Trang công khai: Default, Compare, Guide, Help, Status, Error
   └─ App_Code/  (logic dùng chung)
        DataAccess.cs           Truy cập DB, 100% SqlParameter
        PasswordHasher.cs       PBKDF2 + salt
        AuthHelper.cs           Session, RequireRole, AuditLog
        WalletService.cs        Ví/giao dịch/mã giảm giá (transaction)
        ProvisioningService.cs  Cấp máy, kiểm tra node, gia hạn, hủy
        PlanPricing.cs          Badge còn slot, giá theo kỳ
        ReferralCode.cs         Mã giới thiệu + số kiểm tra
   │  ADO.NET (SqlConnection/SqlCommand tham số hóa)
SQL Server — database CloudCampus (18 bảng)
```

Nguyên tắc: trang `.aspx` chỉ lo giao diện/sự kiện; nghiệp vụ tiền và cấp
máy nằm ở `App_Code` để dùng chung và kiểm tra tập trung; mọi truy vấn đi
qua `DataAccess` với `SqlParameter`. Giao diện theo design system Stitch:
gradient xanh dương–teal, thẻ bo tròn, nhãn tiếng Việt, 29 màn hình thiết
kế trong `docs/stitch/` làm chuẩn thị giác.

## Chương 6. Chức năng theo vai trò

### 6.1. Khách và Customer

- Trang chủ/bảng giá từ database, badge Còn/Hết slot, giá kỳ kèm % giảm;
  so sánh gói; hướng dẫn RDP/SSH/NAS; trạng thái node công khai.
- Đăng ký/đăng nhập (khóa 15 phút sau 5 lần sai), hồ sơ, đổi mật khẩu.
- Thuê máy: chọn gói/kỳ, áp mã giảm giá, trừ ví trong transaction, cấp máy
  khi node đủ tài nguyên; gia hạn (thiếu số dư → Suspended), hủy máy hoàn
  tiền phần ngày chưa dùng, bật/tắt máy.
- Console mô phỏng kèm lệnh mẫu chỉ-đọc và nhật ký sử dụng; snapshot tối đa
  10/máy; Marketplace cài WordPress/JupyterLab/Ollama/n8n/MySQL/Redis mô
  phỏng lên máy đang chạy của chính mình.
- Ví nạp mệnh giá sẵn (mô phỏng), hóa đơn, thông báo, API Key (tối đa 10
  key hoạt động, hiện một lần), giới thiệu bạn bè bằng mã/link `?ref=`,
  ticket hỗ trợ đính kèm ảnh.

### 6.2. Technician

- Xem danh sách/mức dùng node; xem và xử lý ticket hỗ trợ được giao.

### 6.3. Admin

- Dashboard KPI + biểu đồ doanh thu CSS; CRUD gói/node/mã giảm giá sửa trực
  tiếp trên GridView; quản lý người dùng; báo cáo; xuất CSV doanh
  thu/giao dịch/người dùng; giám sát node và cảnh báo (tài nguyên ≥ 85%,
  node tạm ngưng, máy sắp hết hạn); xem audit log.

## Chương 7. Bảo mật

- **SQL Injection:** mọi truy vấn qua `SqlParameter`, không nối chuỗi SQL
  với dữ liệu người dùng; kiểm tra tĩnh toàn repo không có nối chuỗi/`string.Format` SQL.
- **Mật khẩu:** PBKDF2-SHA256 100.000 vòng + salt ngẫu nhiên 16 byte, so
  sánh hằng thời gian; khóa tài khoản 15 phút sau 5 lần sai; thông báo lỗi
  không tiết lộ email tồn tại hay không; session timeout 30 phút.
- **Phân quyền/IDOR:** `AuthHelper.RequireRole` kiểm tra server-side từng
  trang; truy vấn máy/snapshot/API key luôn kèm `UserId` của session.
- **XSS:** `HtmlEncode` mọi chuỗi từ database/người dùng khi hiển thị.
- **API Key:** sinh bằng bộ ngẫu nhiên mật mã học, chỉ lưu hash SHA-256 +
  prefix, key gốc không vào ViewState/audit log.
- **Upload:** whitelist jpg/png, tối đa 2 MB, đổi tên GUID ngẫu nhiên.
- **CSV injection:** ô bắt đầu `= + - @` được tiền tố dấu nháy khi xuất;
  không xuất mật khẩu/hash.
- **Audit log:** đăng nhập, thuê/hủy máy, nạp tiền, thao tác admin ghi kèm IP.
- Tài khoản mẫu trong README ghi rõ chỉ dùng local/demo, phải đổi/xóa
  trước khi triển khai thật.

## Chương 8. Kiểm thử và giới hạn

### 8.1. Kiểm thử đã thực hiện (kiểm tra tĩnh)

Do môi trường phát triển là Linux (không có .NET Framework/SQL Server),
nhóm kiểm tra tĩnh từng đợt và ghi lại kết quả, **không bịa kết quả chạy thật**:

- Handler trong markup khớp code-behind; control tham chiếu tồn tại;
  cân bằng ngoặc C#/thẻ ASP.NET/CSS.
- `RequireRole` đúng vai trò từng trang; menu theo vai trò.
- Không nối chuỗi SQL với input, không `string.Format` SQL; whitelist cho
  mệnh giá nạp, kỳ gia hạn, ứng dụng Marketplace, loại xuất CSV.
- Giới hạn nguyên tử: tối đa 10 API key/snapshot kiểm tra trong câu INSERT
  có khóa chống race condition.

### 8.2. Việc còn phải kiểm chứng khi chạy thật

- Biên dịch/chạy trên Windows + Visual Studio + SQL Server (F5, IIS Express),
  chạy script/migration, kiểm tra luồng thuê–gia hạn–hủy–hoàn tiền bằng
  tài khoản mẫu, chụp màn hình thật cho báo cáo/demo.
- Kiểm thử bảo mật động: thử SQLi/XSS/phân quyền chéo vai trò trên bản chạy.

### 8.3. Giới hạn mô phỏng (ghi rõ)

Cấp máy, nạp tiền, console, snapshot, cài ứng dụng, thưởng giới thiệu
(20.000 đ/người chưa cộng ví), uptime trang trạng thái đều là mô phỏng;
API Key chưa có endpoint API thật để xác thực; chưa có quên mật khẩu thật;
biểu đồ doanh thu chưa trừ hoàn tiền. Badge còn slot tính theo tổng tài
nguyên trống mọi node — trường hợp tổng đủ nhưng không node đơn lẻ nào đủ
thì khi thuê vẫn báo hết tài nguyên.

## Chương 9. Hướng phát triển

1. Tích hợp hypervisor thật (Proxmox/Hyper-V/KVM) và Docker GPU; console
   SSH/RDP thật qua gateway; snapshot sao lưu đĩa thật.
2. Cổng thanh toán thật (VietQR/ví điện tử), hóa đơn VAT, tự động gia hạn
   có thông báo trước và ân hạn.
3. Endpoint API thật xác thực bằng API Key, đo lường sử dụng theo giờ/phút,
   giới hạn tốc độ.
4. Quên mật khẩu qua email, xác thực hai lớp, đăng nhập bằng tài khoản
   trường (.edu.vn) và ưu đãi sinh viên xác minh tự động.
5. Ứng dụng di động, đa ngôn ngữ, báo cáo PDF/Excel theo lịch, tường lửa/
   DNS/SSL tự phục vụ như màn hình thiết kế Stitch đã phác.

## Chương 10. Phân công nhóm (mẫu)

| Thành viên | Phần việc |
|---|---|
| Ly Ly (cộng tác viên AI) | Khung project, `App_Code` (bảo mật, ví, cấp máy), database, trang khách, mở rộng tính năng |
| Trinh (TrinhTrinh-TM) | UI/design system, trang người dùng, review code (gồm ví/hóa đơn), kiểm thử, tài liệu/demo |
| MinhTriTM (trưởng nhóm) | Chốt yêu cầu, khảo sát EZYCLOUDX, demo, nộp bài, quyết định phạm vi |

> Bảng phân công trên là mẫu theo thỏa thuận làm việc của nhóm; khi nộp bài
> chính thức cần thay bằng họ tên/MSSV thật của từng thành viên và tỉ lệ
> đóng góp nếu giảng viên yêu cầu.

---

## Phụ lục. Cách chạy nhanh

1. Chạy `Database/CloudCampus.sql` trong SSMS (tự tạo database + dữ liệu mẫu).
2. Visual Studio → File → Open → Web Site → chọn thư mục project.
3. Sửa chuỗi kết nối `CloudCampusDb` trong `Web.config` nếu cần.
4. F5 (IIS Express); đăng nhập bằng tài khoản mẫu trong README (chỉ local/demo).
