# CloudCampus — Web bán/thuê cloud cho sinh viên

Bài tập lớn **ASP.NET Web Forms (.NET Framework 4.8.1) + SQL Server**.
Thuê VPS làm bài tập, GPU train AI theo giờ, lưu trữ dataset, gói API —
trả bằng ví nội bộ, không cần thẻ ngân hàng. Cấp máy mô phỏng có kiểm tra
tài nguyên node thật trong database.

Repo: https://github.com/MinhTriTM/CloudCampus

## Kiến trúc

```
CloudCampus/
├── App_Code/
│   ├── DataAccess.cs          Truy cập DB, 100% SqlParameter (chống SQL Injection)
│   ├── PasswordHasher.cs      PBKDF2 + salt, so sánh hằng thời gian
│   ├── AuthHelper.cs          Session + phân quyền server-side + AuditLog
│   ├── WalletService.cs       Ví, giao dịch, mã giảm giá (transaction + khóa dòng)
│   ├── ProvisioningService.cs Cấp máy, kiểm tra node, gia hạn, hủy/hoàn tiền
│   ├── ReferralCode.cs        Mã giới thiệu suy ra từ UserId + số kiểm tra
│   ├── SystemSettings.cs      Cài đặt hệ thống mô phỏng (bảng Settings, đọc fail-safe)
│   └── CsvExport.cs           Xuất CSV dùng chung: quote chuẩn + chống CSV injection
├── Account/    Login, Register (khóa 15 phút sau 5 lần sai, nhận ?ref= giới thiệu),
│               ChangePassword
├── Customer/   Plans (tìm/lọc/thuê), MyMachines, MachineDetail, Console (mô phỏng),
│               Snapshots (mô phỏng), Marketplace (ứng dụng một chạm, mô phỏng),
│               Firewall (quy tắc theo máy, mô phỏng), DockerGpu (thuê container GPU
│               theo giờ, mô phỏng), Reports (báo cáo cá nhân + xuất CSV),
│               Referral, Wallet, Invoices, Notifications, ApiKeys, Profile, Support
├── Admin/      Dashboard (biểu đồ doanh thu CSS), Monitoring (giám sát node/cảnh báo),
│               Plans/Nodes/Coupons (sửa trực tiếp trên GridView), Users, Reports,
│               ExportCsv, SystemSettings (bảo trì/giảm kỳ/thưởng giới thiệu), AuditLogs
├── Guide.aspx  Hướng dẫn RDP/SSH/NAS/nạp ví công khai; Status.aspx trạng thái node
│               công khai (uptime mô phỏng), Compare, Help, Error
├── Tech/       Nodes, Tickets
├── Database/   CloudCampus.sql (tạo DB + seed)
├── Scripts/    TaoHashMatKhau.ps1
├── Site.Master + Content/site.css
└── Web.config  Chuỗi kết nối CloudCampusDb
```

Bảng dữ liệu: `Roles, Users, ApiKeys, Plans, Nodes, Wallets, VirtualMachines,
Snapshots, FirewallRules, Settings, Transactions, Invoices, Coupons, UsageLogs,
SupportTickets, AuditLogs`
— khóa ngoại và ràng buộc CHECK đầy đủ (tài nguyên dùng không vượt tổng,
số dư không âm, trạng thái máy/ticket theo danh sách).

## Cách chạy (Windows + Visual Studio)

1. Cài SQL Server (Express/LocalDB) và SSMS. Mở `Database/CloudCampus.sql`,
   chạy toàn bộ — script tự tạo database `CloudCampus` và dữ liệu mẫu.
   Nếu database đã tạo từ bản cũ và muốn giữ dữ liệu, chỉ cần chạy thêm:
   `ALTER TABLE Users ADD Phone NVARCHAR(20) NULL;` (cột số điện thoại cho trang Hồ sơ)
   và tạo bảng API Key:

   ```sql
   CREATE TABLE ApiKeys (
       Id INT IDENTITY(1,1) PRIMARY KEY,
       UserId INT NOT NULL REFERENCES Users(UserId),
       Name NVARCHAR(100) NOT NULL,
       KeyHash NVARCHAR(64) NOT NULL,
       Prefix NVARCHAR(20) NOT NULL,
       IsActive BIT NOT NULL DEFAULT 1,
       CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
       LastUsedAt DATETIME NULL
   );
   CREATE INDEX IX_ApiKeys_UserId_IsActive ON ApiKeys(UserId, IsActive);
   ```

   Và migration cho snapshot + giới thiệu bạn bè:

   ```sql
   ALTER TABLE Users ADD ReferredByUserId INT NULL REFERENCES Users(UserId);

   CREATE TABLE Snapshots (
       Id INT IDENTITY(1,1) PRIMARY KEY,
       VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
       Name NVARCHAR(100) NOT NULL,
       SizeGB DECIMAL(10,2) NOT NULL CHECK (SizeGB > 0),
       CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
   );
   CREATE INDEX IX_Snapshots_VmId_CreatedAt ON Snapshots(VmId, CreatedAt DESC);
   ```

   Và migration cho tường lửa + cài đặt hệ thống:

   ```sql
   CREATE TABLE FirewallRules (
       Id INT IDENTITY(1,1) PRIMARY KEY,
       VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
       Port INT NOT NULL CHECK (Port BETWEEN 1 AND 65535),
       Protocol NVARCHAR(10) NOT NULL CHECK (Protocol IN ('TCP','UDP')),
       Action NVARCHAR(10) NOT NULL CHECK (Action IN ('Allow','Deny')),
       SourceIp NVARCHAR(45) NOT NULL,
       CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
   );
   CREATE INDEX IX_FirewallRules_VmId ON FirewallRules(VmId, Port);

   CREATE TABLE Settings (
       [Key] NVARCHAR(100) NOT NULL PRIMARY KEY,
       [Value] NVARCHAR(500) NOT NULL
   );
   INSERT INTO Settings([Key], [Value]) VALUES
   ('maintenance_mode', '0'),
   ('maintenance_message', N'Hệ thống đang bảo trì theo kế hoạch. Máy ảo hiện tại vẫn hoạt động; vui lòng quay lại sau ít phút.'),
   ('term_discount_3m', '5'),
   ('term_discount_6m', '10'),
   ('term_discount_12m', '15'),
   ('referral_reward', '20000');
   ```
2. Mở Visual Studio → **File → Open → Web Site** → chọn thư mục `CloudCampus`
   (dạng Web Site Project, code trong `App_Code` biên dịch động, không cần
   file `.sln`/`.csproj` hay `.designer.cs`).
3. Sửa chuỗi kết nối trong `Web.config` nếu máy không dùng `.\SQLEXPRESS`
   (ví dụ LocalDB: `(localdb)\MSSQLLocalDB`).
4. Nhấn F5 (IIS Express). Trang chủ hiện danh sách gói mẫu.

## Tài khoản mẫu (chỉ dùng local/demo)

> Cảnh báo: các tài khoản và mật khẩu dưới đây chỉ dành cho chạy local và
> demo trên lớp. Trước khi triển khai thật phải đổi mật khẩu hoặc xóa
> toàn bộ dữ liệu seed mẫu.

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Admin | admin@cloudcampus.local | Admin@123 |
| Technician | tech@cloudcampus.local | Tech@123 |
| Customer | user@cloudcampus.local | User@123 |

Ví của Customer mẫu có sẵn 500.000 đ để thuê thử. Mã giảm giá mẫu:
`SINHVIEN20` (giảm 20%), `GPU10` (giảm 10% gói GPU T4).
Đổi mật khẩu: chạy `Scripts/TaoHashMatKhau.ps1` lấy hash rồi UPDATE Users.

## Cơ chế nghiệp vụ

- **Tính giá** theo tháng (và hiển thị giá/giờ cho GPU), áp mã giảm giá
  có hạn dùng, giới hạn lượt, giới hạn theo gói.
- **Cấp máy**: chỉ cấp khi node còn đủ CPU/RAM/SSD/GPU; trừ ví trong
  transaction có khóa dòng chống bấm đúp/race condition; ghi hóa đơn,
  log sử dụng và audit log.
- **Gia hạn**: không đủ số dư thì máy chuyển `Suspended` thay vì trừ âm.
- **Hủy máy**: trả tài nguyên về node, hoàn tiền phần ngày chưa dùng.
- **Ví**: nạp mô phỏng, mọi biến động ghi `Transactions`.
- **API Key**: khách tự tạo/thu hồi key `cc_live_…`, hiển thị key gốc đúng
  một lần, database chỉ lưu hash SHA-256 + prefix; tối đa 10 key đang
  hoạt động mỗi tài khoản.
- **Console**: khối console mô phỏng theo từng máy (không SSH/RDP thật),
  kèm lệnh mẫu chỉ-đọc và nhật ký sử dụng.
- **Xuất CSV**: Admin xuất doanh thu/giao dịch/người dùng (không xuất
  mật khẩu/hash), có BOM UTF-8 cho Excel và chống CSV injection.
- **Trạng thái hệ thống**: trang `Status.aspx` công khai hiện mức dùng
  node và tổng máy đang chạy; uptime là mô phỏng, ghi rõ trên trang.
- **Giao diện sáng/tối**: nút chuyển theme trên header, lưu lựa chọn ở
  `localStorage` khóa `cloudcampus-theme`, không dùng CDN.
- **Snapshot**: mỗi máy tối đa 10 ảnh chụp mô phỏng (chỉ ghi siêu dữ liệu
  tên/dung lượng ước lượng, không sao lưu đĩa thật); tạo/xóa đều kiểm tra
  quyền sở hữu máy ở server và ghi audit log.
- **Marketplace một chạm**: WordPress/JupyterLab/Ollama/n8n/MySQL/Redis theo
  danh mục whitelist trong code; cài mô phỏng lên máy đang chạy của chính
  mình, ghi `UsageLogs` + `AuditLogs` làm lịch sử cài đặt.
- **Giới thiệu bạn bè**: mã `CC-000123-45` suy ra từ UserId kèm số kiểm tra,
  link đăng ký `?ref=MÃ`; đăng ký kiểm tra lại người giới thiệu tồn tại/đang
  hoạt động rồi lưu `Users.ReferredByUserId`. Trang thống kê che email người
  được giới thiệu; thưởng 20.000 đ/người chỉ là con số mô phỏng, chưa cộng ví.
- **Giám sát Admin**: mức dùng CPU/RAM/SSD/GPU từng node, máy đang chạy và
  cảnh báo node tạm ngưng/tài nguyên từ 85%/máy tạm ngưng/sắp hết hạn 7 ngày.
- **Hướng dẫn công khai** (`Guide.aspx`): kết nối RDP cho Windows, SSH cho
  Linux, NAS bền vững (ổ Z: / `/mnt/nas`), nạp ví/gia hạn và cảnh báo
  hủy máy mất dữ liệu vĩnh viễn.
- **Tường lửa theo máy** (`Customer/Firewall.aspx?vm=`): CRUD quy tắc
  cổng/giao thức TCP-UDP/Cho phép-Chặn/IP nguồn (IPv4 hoặc CIDR, validate
  ở server), tối đa 50 quy tắc/máy; cảnh báo rõ khi mở cổng quản trị
  22/3389 cho `0.0.0.0/0`. Quy tắc là mô phỏng, chưa áp lên firewall thật.
- **Docker GPU theo giờ** (`Customer/DockerGpu.aspx`): chọn image whitelist
  PyTorch/TensorFlow/JupyterLab/Ollama, gói GPU và số giờ (1–72); trừ ví,
  giữ tài nguyên node, tạo máy/container mô phỏng, ghi `Transactions` +
  `UsageLogs` + `AuditLogs` trong **một transaction SQL nguyên tử** —
  thiếu số dư hoặc hết GPU trống thì rollback, không trừ tiền.
- **Báo cáo cá nhân** (`Customer/Reports.aspx`): lọc theo khoảng ngày
  (tối đa 366 ngày), tổng nạp/chi/hoàn, giao dịch và máy thuê trong kỳ,
  xuất CSV giao dịch của chính mình có chống CSV injection.
- **Cài đặt hệ thống** (`Admin/SystemSettings.aspx`): bật/tắt banner bảo trì
  trên `Status.aspx` (không khóa đăng nhập/thuê máy), % giảm giá kỳ
  3/6/12 tháng áp vào hiển thị giá theo kỳ, thưởng giới thiệu áp vào con số
  mô phỏng trang Referral. Lưu bảng `Settings`, ghi audit; đọc cài đặt
  fail-safe nên DB cũ chưa có bảng vẫn chạy với giá trị mặc định.

## Bảo mật (phần trình bày với thầy)

- **SQL Injection**: mọi truy vấn qua `DataAccess` với `SqlParameter`,
  không nối chuỗi SQL với input người dùng ở bất kỳ đâu.
- **Mật khẩu**: PBKDF2-SHA256 100.000 vòng + salt ngẫu nhiên 16 byte,
  so sánh hằng thời gian; khóa tài khoản 15 phút sau 5 lần đăng nhập sai.
- **XSS**: `HtmlEncode` khi hiển thị tên/ghi chú/tiêu đề do người dùng nhập.
- **Phân quyền**: `AuthHelper.RequireRole` kiểm tra ở server từng trang
  (Admin/Technician/Customer), ẩn menu chỉ là giao diện.
- **Upload ảnh hỗ trợ**: whitelist jpg/png, tối đa 2MB, đổi tên ngẫu nhiên GUID.
- **Audit log**: đăng nhập, thuê/hủy máy, nạp tiền, thao tác admin đều ghi log kèm IP.
- Session timeout 30 phút; thông báo lỗi đăng nhập không tiết lộ email có tồn tại hay không.
- **API Key**: sinh bằng bộ ngẫu nhiên mật mã học, chỉ lưu SHA-256 hex,
  key gốc không vào ViewState/audit log; thu hồi kiểm tra đúng chủ sở hữu.
- **CSV injection**: ô bắt đầu bằng `=`, `+`, `-`, `@` được tiền tố dấu
  nháy đơn khi xuất CSV để Excel không chạy công thức.

## Phân công

- **Ly Ly**: khung project, App_Code (bảo mật, ví, cấp máy), database, trang khách.
- **Trinh (TrinhTrinh-TM)**: UI/design system, trang người dùng, review code
  (gồm logic ví/hóa đơn), kiểm thử, tài liệu/demo.
- **MinhTriTM**: chốt yêu cầu, demo, nộp bài.

## Checklist 7 ngày (26/12/2026 → nộp)

- [x] Ngày 1: khung project, database, đăng nhập/phân quyền, thuê máy, ví
- [ ] Ngày 2: chạy thật trên VS + SQL Server, sửa lỗi biên dịch/kết nối
- [x] Ngày 3: hoàn thiện CRUD Admin (sửa trực tiếp trên GridView), biểu đồ doanh thu CSS trên Dashboard
- [x] Ngày 4: trang chi tiết máy (gia hạn/hủy), đổi mật khẩu; còn quên mật khẩu mô phỏng
- [ ] Ngày 5: kiểm thử bảo mật (SQLi/XSS/phân quyền), dữ liệu demo đẹp
- [ ] Ngày 6: viết báo cáo + slide, chụp màn hình
- [ ] Ngày 7: đóng gói nộp, rehearsal vấn đáp

## Giới hạn đã biết

- Cấp máy và nạp tiền là **mô phỏng** (không tạo VM thật, không cổng thanh toán).
  Console, snapshot, cài ứng dụng Marketplace, thưởng giới thiệu, quy tắc tường
  lửa, container Docker GPU, banner bảo trì và uptime trên trang trạng thái cũng
  là mô phỏng, không kết nối máy thật. Máy Docker GPU hết giờ không tự xóa —
  hủy máy để trả tài nguyên về node.
  API Key mới quản lý vòng đời key, chưa có endpoint API thật để xác thực key.
- Chưa có quên mật khẩu; biểu đồ doanh thu tính từ Transactions âm (thuê/gia hạn), chưa trừ hoàn tiền.
- Cần kiểm chứng chạy thật trên Windows/VS (khung dựng trên Linux).
