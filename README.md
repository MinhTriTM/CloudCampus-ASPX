# CloudCampus — Web bán/thuê cloud cho sinh viên

Bài tập lớn **ASP.NET Web Forms (.NET Framework 4.8.1) + SQL Server**.
Thuê VPS làm bài tập, GPU train AI theo giờ, lưu trữ dataset, gói API —
trả bằng ví nội bộ, không cần thẻ ngân hàng. Cấp máy mô phỏng có kiểm tra
tài nguyên node thật trong database.

Repo: https://github.com/MinhTriTM/CloudCampus-ASPX

## Kiến trúc

```
CloudCampus/
├── App_Code/
│   ├── DataAccess.cs          Truy cập DB, 100% SqlParameter (chống SQL Injection)
│   ├── PasswordHasher.cs      PBKDF2 + salt, so sánh hằng thời gian
│   ├── AuthHelper.cs          Session + phân quyền server-side + AuditLog
│   ├── WalletService.cs       Ví, giao dịch, token chống bấm đúp (transaction + khóa dòng)
│   ├── RequestToken.cs        Token idempotency cho form thuê/nạp/gia hạn/Docker GPU
│   ├── ProvisioningService.cs Cấp máy, kiểm tra node, gia hạn, hủy/hoàn tiền
│   ├── ReferralCode.cs        Mã giới thiệu suy ra từ UserId + số kiểm tra
│   ├── SystemSettings.cs      Cài đặt hệ thống mô phỏng (bảng Settings, đọc fail-safe)
│   ├── PlanPricing.cs         Tính giá gói theo kỳ (tháng/quý/năm, giảm giá kỳ, giá/giờ GPU)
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
├── Database/   CloudCampus.sql (1 script idempotent: tạo DB/bảng/cột/seed còn thiếu, chạy lại không xóa dữ liệu)
├── Scripts/    TaoHashMatKhau.ps1 (tạo hash mật khẩu), deploy-iis.ps1 (deploy IIS 1 chạm:
│               chạy SQL + assert 16 OK, cập nhật Web.config đích, cấp quyền SQL AppPool,
│               tắt debug bản deploy, kiểm tra Status.aspx), cloudcampus-ui.js (JS giao diện dùng chung)
├── docs/       deploy-guide.md (Docker/CI/IIS), báo cáo đồ án, slide thuyết trình
├── Dockerfile + docker-compose.yml + .env.example
│               Windows container IIS; compose truyền CLOUDCAMPUS_DB_CONNECTION
│               (SQL authentication qua host.docker.internal, không Integrated Security)
├── .github/workflows/ci-cd.yml
│               CI biên dịch + chạy SQL 2 lần assert 16 dòng OK, đóng gói
│               CloudCampus-release.zip (deploy) và CloudCampus-submission.zip (nộp bài)
├── Site.Master + Content/site.css
└── Web.config  Chuỗi kết nối CloudCampusDb (dev; Docker/production ghi đè bằng
                biến môi trường CLOUDCAMPUS_DB_CONNECTION)
```

Bảng dữ liệu: `Roles, Users, ApiKeys, Plans, Nodes, Wallets, VirtualMachines,
Snapshots, FirewallRules, Settings, Transactions, Invoices, Coupons, UsageLogs,
SupportTickets, AuditLogs`
— khóa ngoại và ràng buộc CHECK đầy đủ (tài nguyên dùng không vượt tổng,
số dư không âm, trạng thái máy/ticket theo danh sách).

## Cách chạy (Windows + Visual Studio + SQL Server)

Chuẩn bị: Visual Studio 2022 (workload **ASP.NET and web development**,
kèm IIS Express) và SQL Server Express hoặc LocalDB + SSMS.

1. **Tạo/nâng cấp database** — mở SSMS, kết nối instance SQL của máy,
   mở file `Database/CloudCampus.sql`, bấm **Execute** chạy toàn bộ.
   Script là **idempotent**: tạo database `CloudCampus` nếu chưa có,
   tạo đủ **16 bảng** (`Roles, Users, ApiKeys, Plans, Nodes, Wallets,
   VirtualMachines, Snapshots, FirewallRules, Settings, Transactions,
   Invoices, Coupons, UsageLogs, SupportTickets, AuditLogs`), bổ sung
   cột/index còn thiếu cho DB cũ và chèn dữ liệu mẫu còn thiếu.
   **Chạy lại nhiều lần không lỗi và không xóa dữ liệu** — không cần
   chạy migration tay riêng nữa. Cuối script có bảng đối chiếu 16 bảng,
   tất cả phải hiện `OK`.
2. **Mở project** — Visual Studio → **File → Open → Web Site…** → chọn
   thư mục gốc của repo (thư mục chứa `Web.config` và `Default.aspx`).
   Đây là Web Site Project: code trong `App_Code` biên dịch động,
   không có file `.sln`/`.csproj`/`.designer.cs`, không cần NuGet restore.
3. **Chuỗi kết nối** — mở `Web.config`, khóa `CloudCampusDb` mặc định là
   `Server=.\SQLEXPRESS;Database=CloudCampus;Trusted_Connection=True;...`.
   Nếu dùng LocalDB, đổi thành
   `Server=(localdb)\MSSQLLocalDB;Database=CloudCampus;Trusted_Connection=True;...`.
   Tài khoản Windows đăng nhập VS phải có quyền vào database (Trusted_Connection).
4. **Chạy** — đặt `Default.aspx` làm trang bắt đầu (chuột phải →
   *Set As Start Page* nếu cần) rồi nhấn **F5** (IIS Express, cổng ngẫu
   nhiên dạng `http://localhost:xxxxx/`). Trang chủ hiện danh sách gói mẫu.
5. **Đăng nhập demo** bằng tài khoản ở mục dưới; thuê thử một gói bằng
   ví mẫu 500.000 đ, kiểm tra trang Máy của tôi, Ví, Hóa đơn.
6. **Lỗi thường gặp**: *Cannot open database* → chưa chạy script ở bước 1
   hoặc sai tên instance trong `Web.config`; *Login failed* → tài khoản
   Windows chưa có quyền SQL; trang trắng/lỗi biên dịch → chụp nguyên
   văn thông báo lỗi (file + dòng) gửi kèm khi báo lỗi.

> Đã biên dịch và chạy kiểm chứng thực tế trên Windows 11 + .NET Framework 4.8.1
> (`aspnet_compiler.exe` Exit code 0) + SQL Server Express (`CloudCampus.sql`
> chạy 2 lần idempotent, 16/16 bảng `OK`) + IIS Express (HTTP 200).

## Triển khai (Docker / IIS / CI)

Chi tiết đầy đủ: [`docs/deploy-guide.md`](docs/deploy-guide.md). Tóm tắt:

- **Docker (Windows Containers)**: sao chép `.env.example` thành `.env`,
  điền `CLOUDCAMPUS_DB_CONNECTION` bằng SQL authentication trỏ
  `host.docker.internal,1433` (container không dùng Integrated Security
  của host; `DataAccess` ưu tiên biến môi trường này hơn `Web.config`),
  rồi `docker compose up -d --build`.
- **IIS**: chạy PowerShell Administrator
  `.\Scripts\deploy-iis.ps1 -SqlServer ".\SQLEXPRESS" -Port 8080` —
  script chạy SQL + assert 16 dòng `OK`, cập nhật `Web.config` đích theo
  `-SqlServer`, cấp quyền SQL cho AppPool identity, đặt `debug="false"`
  ở bản deploy và kiểm tra `Status.aspx` HTTP 200.
- **CI**: GitHub Actions biên dịch ASP.NET, chạy `CloudCampus.sql` hai
  lần trên LocalDB với assert đủ 16 dòng `OK` mỗi lần, đóng gói
  `CloudCampus-release.zip` (deploy trực tiếp, không kèm
  Database/Docker/compose/README/.env.example) và
  `CloudCampus-submission.zip` (nộp bài: source + SQL + báo cáo/slide).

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
- **Cấp máy**: chỉ cấp khi node còn đủ CPU/RAM/SSD/GPU; khóa gói/ví/node/
  coupon và trừ ví + cấp máy + hóa đơn trong **một transaction** chống
  race condition; thiếu tiền/hết node thì không tiêu lượt coupon. Coupon
  đã nhập mà sai/hết hạn/hết lượt/không đúng gói thì báo lỗi rõ và không
  thuê, không lặng lẽ thuê giá đầy đủ.
- **Chống bấm đúp**: thuê/nạp/gia hạn/Docker GPU mang token idempotency
  trong ViewState, lưu ở `Transactions.IdempotencyKey` với index unique
  theo người dùng; bấm đúp hoặc F5 gửi lại không trừ/cộng tiền lần hai.
  Sau mỗi lần thành công token được đổi mới cho thao tác chủ đích tiếp theo.
- **Bật/tắt máy**: chỉ bật `Running` khi máy không `Suspended`, không
  `Cancelled` và còn hạn; máy tạm dừng/quá hạn phải nạp tiền + gia hạn,
  không bật trực tiếp miễn phí và không lách qua trạng thái `Stopped`.
- **Gia hạn**: thiếu số dư chỉ tạm dừng máy **đã quá hạn**; máy còn hạn
  đã trả giữ nguyên trạng thái khi gia hạn sớm thất bại.
- **Hủy máy**: trả tài nguyên về node, hoàn tiền cộng theo từng kỳ hóa
  đơn (`PeriodStart`/`PeriodEnd`) nên gia hạn sớm chồng kỳ không hoàn
  trùng phần đã dùng; mỗi kỳ trần bằng số đã trả của kỳ đó, hủy hai lần
  không hoàn hai lần.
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
- [x] Ngày 2: chạy thật trên VS/IIS Express + SQL Server, sửa toàn bộ lỗi biên dịch/kết nối/SQL
- [x] Ngày 3: hoàn thiện CRUD Admin (sửa trực tiếp trên GridView), biểu đồ doanh thu CSS trên Dashboard
- [x] Ngày 4: trang chi tiết máy (gia hạn/hủy), đổi mật khẩu; còn quên mật khẩu mô phỏng
- [x] Ngày 5: rà soát logic tiền nguyên tử (thuê/gia hạn/hủy/coupon/doanh thu ròng), script SQL idempotent 16 bảng, focus-visible/bảng hẹp (27/12)
- [x] Ngày 6: báo cáo 10 chương + slide 14 trang trong `docs/` (chụp màn hình thật sau khi chạy Windows)
- [ ] Ngày 7: đóng gói nộp, rehearsal vấn đáp

## Checklist nộp bài

- [ ] Chạy `Database/CloudCampus.sql` trong SSMS, bảng đối chiếu đủ 16 dòng `OK`
- [ ] Mở Web Site trong Visual Studio, F5 không lỗi biên dịch, trang chủ hiện gói mẫu
- [ ] Đăng nhập đủ 3 vai trò demo (Admin/Technician/Customer)
- [ ] Thuê thử 1 gói bằng ví mẫu + mã `SINHVIEN20`, thấy máy ở Máy của tôi, hóa đơn và giao dịch ví khớp
- [ ] Gia hạn và hủy máy thử: hoàn tiền phần chưa dùng vào ví, hủy lần hai không hoàn nữa
- [ ] Chạy lại `Database/CloudCampus.sql` lần hai trong SSMS: vẫn đủ 16 dòng `OK`, dữ liệu cũ còn nguyên
- [ ] Test DB cũ thiếu cột `Transactions.IdempotencyKey`/`Invoices.PeriodStart`/`PeriodEnd`: chạy script không lỗi `Invalid column name` (khối bổ sung cột và khối tạo index đã tách batch bằng `GO`)
- [ ] Test hủy máy trộn hóa đơn cũ `PeriodStart`/`PeriodEnd` NULL với hóa đơn gia hạn có kỳ: hoàn cả phần chưa dùng của hóa đơn cũ, tổng hoàn không vượt tổng đã trả
- [ ] Test máy `Suspended`/quá hạn: bấm Bật máy bị chặn kèm thông báo, phải gia hạn mới mở lại được
- [ ] Test gia hạn sớm khi ví thiếu tiền nhưng máy còn hạn: báo thiếu tiền, máy không bị `Suspended`
- [ ] Test coupon sai/hết hạn: báo lỗi, không thuê và không trừ ví; bấm đúp thuê/nạp/gia hạn không trừ/cộng hai lần
- [ ] Thuê Docker GPU theo giờ thử, hủy máy hoàn theo số đã trả
- [ ] Kiểm tra dark mode, thu nhỏ cửa sổ (bảng Admin cuộn ngang), Tab thấy vòng focus
- [ ] Chụp màn hình thật thay/đối chiếu ảnh Stitch trong báo cáo + slide
- [ ] Đóng gói: source (không kèm `Uploads/` dữ liệu thật), `Database/CloudCampus.sql`, báo cáo, slide; ghi rõ phần mô phỏng khi trình bày

## Giới hạn đã biết

- Cấp máy và nạp tiền là **mô phỏng** (không tạo VM thật, không cổng thanh toán).
  Console, snapshot, cài ứng dụng Marketplace, thưởng giới thiệu, quy tắc tường
  lửa, container Docker GPU, banner bảo trì và uptime trên trang trạng thái cũng
  là mô phỏng, không kết nối máy thật. Máy Docker GPU hết giờ không tự xóa —
  hủy máy để trả tài nguyên về node.
  API Key mới quản lý vòng đời key, chưa có endpoint API thật để xác thực key.
- Quên mật khẩu là trang mô phỏng (chưa gửi email thật). Doanh thu Admin là doanh thu ròng: thuê/gia hạn/Docker GPU trừ hoàn tiền hủy máy.
- Cần kiểm chứng chạy thật trên Windows/VS (khung dựng trên Linux).
