# Kịch bản Quản lý Hệ thống CloudCampus với 10.000 Người dùng

> **Mục tiêu:** Thiết kế lại giao diện & kiến trúc quản trị (`Admin/*`, `Tech/*`, `Database`) sao cho **1–2 quản trị viên** vẫn có thể tra cứu, kiểm soát và xử lý sự cố trong **vài giây** khi hệ thống đạt **10.000 người dùng** (~50.000+ máy ảo/hóa đơn/giao dịch/audit log).
>
> **Cơ sở dữ liệu báo cáo:** Kết quả kiểm toán độc lập từ **3 subagent** (*Scale & Performance*, *UX & Incident Response*, *Security & Bug Review*) trực tiếp trên mã nguồn hiện tại của `CloudCampus-ASPX`.

---

## 1. Kịch bản Vận hành ở Quy mô 10.000 Người dùng

### Giả định tải thực tế
| Chỉ số | Quy mô 10.000 user | Ghi chú |
|---|---|---|
| Tổng tài khoản (`Users`) | 10.000 | ~1.000–2.500 tài khoản active trong tuần |
| Người dùng đồng thời (peak) | 500–1.500 | Dịp deadline đồ án / thi cuối kỳ |
| Máy ảo (`VirtualMachines`) | 15.000–30.000 | Gồm `Running`, `Stopped`, `Suspended`, `Cancelled` |
| Giao dịch ví (`Transactions`) | 50.000–200.000 | Nạp, thuê, gia hạn, hoàn tiền |
| Nhật ký (`AuditLogs`) | 200.000+ | Tăng liên tục mỗi ngày |
| Ticket sự cố (`SupportTickets`) | 500–2.000 | Dồn cục khi node quá tải hoặc lỗi thanh toán |

### 4 kịch bản sự cố thường gặp & SLA mục tiêu
1. **Khách báo "không vào được máy / bị trừ tiền sai"** → SLA tra cứu **< 10 giây**:
   - Admin gõ `email`, `mã KH-`, `mã VM-`, `IP` hoặc `tên` ngay tại `Admin/Users.aspx` → mở `Admin/UserDetail.aspx` thấy tức thì trạng thái Online/Offline, máy đang chạy, CPU/RAM gần nhất, hóa đơn `DH-...` và 15 giao dịch `GD-...`.
2. **Một cụm Node chạm ngưỡng `>= 85%` CPU/RAM/GPU hoặc bảo trì khẩn** → SLA cô lập **< 30 giây**:
   - `Admin/Monitoring.aspx` hiện cảnh báo đỏ đầu trang, lọc nhanh danh sách máy trên Node bị ảnh hưởng, nhấn vào chủ máy (`UserDetail.aspx`) hoặc tạm ngưng Node (`Admin/Nodes.aspx`) trong transaction nguyên tử (không làm hỏng dữ liệu đang dùng).
3. **Bùng phát gian lận / brute-force đăng nhập / tài khoản spam** → SLA khóa **< 15 giây**:
   - Lọc ngay `Tài khoản bị khóa` hoặc `Đang Online` trên `Admin/Users.aspx`, đối chiếu IP trong `Admin/AuditLogs.aspx`, khóa tài khoản có xác nhận (chặn tự khóa chính Admin).
4. **Cần điều chỉnh giá / bật Sale diện rộng hoặc ngừng bán gói lỗi** → SLA áp dụng **< 20 giây**:
   - `Admin/Plans.aspx` sửa hàng loạt trong **một SQL Transaction**, không ghi dở dang; gói đang có máy thuê sẽ báo lỗi thân thiện khi bấm Xóa thay vì sập HTTP 500 (khuyến nghị bỏ tick `Đang bán`).

---

## 2. Những Lỗi & Điểm Yếu Thực tế Đã Phát hiện (Kiểm toán 3 Subagent)

### Mức độ Nghiêm trọng (High)
| # | Vấn đề | Vị trí | Hậu quả ở 10.000 user |
|---|---|---|---|
| H1 | **Admin có thể tự khóa chính mình** | `Admin/Users.aspx.cs`, `Admin/UserDetail.aspx.cs` | Đảo `IsActive = 1 - IsActive` không kiểm tra `CurrentUserId` hay Admin cuối cùng → mất quyền quản trị toàn hệ thống. |
| H2 | **Sai chu kỳ khi gia hạn gói Năm (`Yearly`)** | `App_Code/ProvisioningService.cs` (`RenewMachine`) | Thu tiền cả năm (`PricePerMonth` là giá năm) nhưng chỉ cộng `AddMonths(months)` thay vì `months * 12`. |
| H3 | **Xóa Gói / Node đang dùng gây sập HTTP 500** | `Admin/Plans.aspx.cs`, `Admin/PlanDetail.aspx.cs`, `Admin/Nodes.aspx.cs` | `DELETE` không kiểm tra khóa ngoại từ `VirtualMachines` / `Coupons`. |
| H4 | **Batch `Lưu tất cả` không có Transaction & dính race TOCTOU** | `Admin/Plans.aspx.cs`, `Admin/Nodes.aspx.cs` | Lỗi giữa vòng lặp làm dữ liệu cập nhật nửa vời; `Nodes` kiểm tra `Used` không khóa dòng `UPDLOCK` → có thể giảm `Total < Used` khi khách thuê đồng thời. |

### Mức độ Hiệu năng / Quy mô (Critical Scale)
| # | Vấn đề | Vị trí | Hậu quả ở 10.000 user |
|---|---|---|---|
| S1 | **Nạp toàn bộ bảng `Users` kèm `PasswordHash`** | `Admin/Users.aspx.cs` | `SELECT u.*` không phân trang, không lọc → phình HTML/ViewState vài MB, rò dữ liệu nhạy cảm thừa vào bộ nhớ trang. |
| S2 | **Dropdown `ddlUser` chứa toàn bộ email** | `Admin/AuditLogs.aspx.cs` | 10.000 `<option>` trong HTML + ViewState → trình duyệt đơ, postback chậm hoặc vượt giới hạn request. |
| S3 | **`GROUP BY FORMAT(CreatedAt,'yyyy-MM')`** | `Admin/Reports.aspx.cs`, `Admin/ExportCsv.aspx.cs` | Hàm CLR `FORMAT()` cực chậm khi `Transactions` vượt 50.000 dòng. |
| S4 | **Write amplification từ `LastSeenAt`** | `Site.master.cs` | Cập nhật `UPDATE Users SET LastSeenAt=GETDATE()` mỗi 30 giây/user → ở 10k active user tạo ~333 writes/s, tranh chấp lock trên bảng `Users`. |
| S5 | **Thiếu index chiến lược** | `Database/CloudCampus.sql` | Full table scan trên `VirtualMachines`, `Transactions`, `Invoices`, `UsageLogs`, `AuditLogs`, `SupportTickets`. |

### Mức độ UX / Điều hướng & Bảo mật phụ
- **Thanh `subnav` không đồng bộ** giữa các trang `Admin/*`, thiếu lối vào **`/Tech/Tickets.aspx`** cho Admin.
- **`Tech/Tickets.aspx`** không có bộ lọc trạng thái, email người gửi hay ngày tạo.
- **`PlanPricing.SlotColumn`** cộng tổng tài nguyên trống của mọi Node lại thay vì kiểm tra 1 Node đơn lẻ có đủ chỗ hay không (có thể báo "Còn slot" giả).
- **`decimal.TryParse` thiếu `CultureInfo.InvariantCulture`** ở `Admin/Plans.aspx.cs`, `PlanDetail.aspx.cs`, `PlanAdd.aspx.cs`.
- **`Admin/PlanDetail.aspx.cs`** thiếu kiểm tra `IsValidCategory` khi cập nhật.
- **Fallback hoàn tiền trong `ProvisioningService.CancelMachine`** chưa áp `EffectivePrice` nếu máy không có hóa đơn.

---

## 3. Tự Phản Biện (Self-Critique): Vì Sao Giải Pháp Hiện Tại Chưa Đủ Tốt?

Ngay cả sau khi triển khai đợt nâng cấp đầu tiên trong repo này, **chúng ta vẫn phải thẳng thắn thừa nhận các điểm yếu**:

1. **Web Forms + ViewState không lý tưởng cho Console quy mô lớn:**
   - Ngay cả khi đã phân trang 25 dòng/trang, mỗi postback vẫn gửi toàn bộ ViewState. Với dashboard realtime (CPU, Online, Ticket), mô hình **SPA/API JSON** (hoặc SignalR / HTMX) mượt hơn nhiều so với postback toàn trang.
2. **Dùng SQL Server `LastSeenAt` làm Presence là giải pháp tạm:**
   - Giảm tần suất ghi từ 30s → 120s/user chỉ **giảm 4 lần áp lực ghi**, chưa triệt để. Ở quy mô thật 10.000+ user online đồng thời, presence nên lưu ở **Redis / in-memory store có TTL** (`SETEX user:online:{id} 300 1`) rồi đồng bộ nền về DB khi cần báo cáo lịch sử.
3. **Phân trang `OFFSET/FETCH` chậm dần ở trang sâu:**
   - `OFFSET 9975 ROWS` vẫn phải quét qua 9.975 dòng. Đúng chuẩn scale cao hơn là **keyset pagination** (`WHERE UserId < @lastId ORDER BY UserId DESC`).
4. **Tính `HasSlot` và `IP nội bộ` bằng SQL thuần / `Random()`:**
   - `Random()` tạo mới mỗi lần gọi dễ trùng IP khi thuê đồng thời. Cần bảng cấp phát IP (IPAM) có ràng buộc `UNIQUE` hoặc dùng sequence.
5. **Chưa có cảnh báo chủ động (Alerting) & Background Worker:**
   - Admin hiện vẫn phải **mở `Monitoring.aspx` để nhìn** thấy cảnh báo. Hệ thống thật cần worker chạy nền kiểm tra ngưỡng `>= 85%`, máy sắp hết hạn, lỗi thanh toán và đẩy thông báo qua **Telegram/Discord/Email webhook**.

---

## 4. Lộ trình Triển khai (Đã chốt & Hướng phát triển)

### Triển khai NGAY trong phiên này (P0 — Thực dụng, an toàn, tác động lớn)
1. **Database Indexing idempotent** (`Database/CloudCampus.sql` + chạy live SQL Server): tạo các index chiến lược cho `Users(LastSeenAt)`, `VirtualMachines`, `Transactions`, `Invoices`, `UsageLogs`, `AuditLogs`, `SupportTickets`.
2. **Nâng cấp `Admin/Users.aspx(.cs)`**:
   - Bỏ `SELECT u.*` (không kéo `PasswordHash`), chỉ lấy cột cần thiết.
   - Thêm **tìm kiếm server-side** (tên, email, `UserId` / mã `KH-`, IP máy ảo), lọc **Vai trò** (`Customer`/`Admin`/`Technician`), lọc **Trạng thái** (`Online`/`Offline`/`Đã khóa`/`Đang hoạt động`).
   - Thêm **phân trang server-side (`OFFSET/FETCH`, 25 dòng/trang)** + thống kê nhanh (`Tổng`, `Đang Online`, `Đã khóa`).
   - **Chặn Admin tự khóa chính mình** (ở cả `Users.aspx.cs` và `UserDetail.aspx.cs`) + xác nhận JS trước khi khóa.
3. **Sửa `Admin/AuditLogs.aspx(.cs)`**: thay `<asp:DropDownList>` (10.000 email) bằng ô nhập **tìm email** (`txtEmail`).
4. **Sửa bug nghiêm trọng & an toàn dữ liệu**:
   - `App_Code/ProvisioningService.cs`: sửa bug **`RenewMachine` cho gói `Yearly`** (`months * 12`) và fallback `CancelMachine` dùng `EffectivePrice`.
   - `Admin/Plans.aspx.cs` & `Admin/Nodes.aspx.cs`: bọc `btnSaveAll_Click` trong **`SqlTransaction`** (có `UPDLOCK` cho `Nodes`), kiểm tra khóa ngoại trước khi `DELETE` (báo thông báo thân thiện thay vì lỗi 500), thêm `CultureInfo.InvariantCulture` khi parse giá.
   - `Admin/PlanDetail.aspx.cs`: thêm kiểm tra `IsValidCategory` và kiểm tra FK trước khi xóa.
5. **Tối ưu hiệu năng `Reports.aspx.cs` & `ExportCsv.aspx.cs`**: thay `FORMAT(CreatedAt,'yyyy-MM')` bằng `YEAR(CreatedAt), MONTH(CreatedAt)`.
6. **Giảm tải ghi `LastSeenAt`** trong `Site.master.cs` từ `30 giây` → `120 giây`.
7. **Đồng bộ thanh `subnav` Admin** có đầy đủ `Tổng quan | Gói | Node | Người dùng | Giám sát | Mã giảm giá | Báo cáo | Nhật ký | Ticket`.

### Hướng phát triển tiếp theo (P1 / P2)
- **P1:** Chuyển `LastSeenAt` sang Redis/MemoryCache; bổ sung Keyset Pagination; thêm webhook cảnh báo Telegram/Email khi Node `>= 85%` hoặc phát sinh Ticket khẩn.
- **P1:** Streaming CSV bằng `SqlDataReader` (giảm RAM về O(1) khi xuất 10k+ dòng).
- **P2:** Xây dựng REST API + SignalR cho dashboard realtime, bảng IPAM `UNIQUE` chống trùng IP, và tích hợp OpenTelemetry/Application Insights để theo dõi độ trễ P95/P99 từng truy vấn.
