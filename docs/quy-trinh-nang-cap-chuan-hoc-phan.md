# Quy Trình Nâng Cấp CloudCampus-ASPX Chuẩn 100% Học Phần `IN4309N`

> **Mục tiêu:** Bổ sung đầy đủ các thành phần bắt buộc trong giáo trình **Lập trình Web ASPX (DThU — GV: ThS. Trần Kim Hương)** mà **không làm hỏng** các tính năng đã chạy ổn định hiện tại của `CloudCampus-ASPX` (SQL Server, IIS Express, transaction ví nguyên tử, Soft-delete, Chat hỗ trợ, báo cáo, xuất CSV).
>
> **Căn cứ:** `giao_trinh/slide_bg/` (Ch1.1–Ch1.4, Ch2, Ch3, Ch4, Ch7), `.agents/skills/aspnet-webforms-giaotrinh/SKILL.md`, và `NGHIEN-CUU-YEU-CAU-IN4309N.md`.

---

## 0. Đối chiếu Hiện trạng vs Chuẩn Giáo Trình

| Hạng mục học phần | Hiện trạng | Mức ưu tiên nâng cấp |
|---|---|---|
| ASP.NET Web Forms `.aspx` + `.aspx.cs` + `Site.Master` + `.ascx` | Đạt (52 `.aspx`, 48 `.aspx.cs`, 3 `.ascx`) | Giữ nguyên |
| HTML5 / CSS3 / JS thuần (không dùng React/Tailwind/MVC/Core) | Đạt 100% | Giữ nguyên |
| `GridView`, `Repeater`, `FileUpload`, `Session`, `ViewState`, SQL Server | Đạt | Giữ nguyên |
| Bảo mật (`SqlParameter`, `HtmlEncode`, PBKDF2, RBAC) | Đạt | Giữ nguyên |
| **`Validation Controls` (Ch4) + `UnobtrusiveValidationMode="None"`** | **Chưa có (`0` thẻ)** | **P0 — Làm ngay** |
| **`Entity Framework 6` + `LINQ to Entities` (Ch7)** | **Chưa có (`0` file EF6)** | **P0 — Xác nhận GV & làm song song** |
| **`Forms Authentication` (`<authentication mode="Forms">`)** | **Chưa cấu hình** | **P1 — Nên bổ sung** |
| **`CodeBehind=` (`Web Application Project` có `.sln`/`.csproj`)** | Đang dùng `Web Site Project` (`CodeFile=`) | **P2 — Tùy chọn (hỏi GV)** |
| **Báo cáo chuẩn `3` phần / `2` chương + PDM + Diagram + `script.sql`** | Cần rà soát lại `docs/` | **P1 — Trước khi nộp** |

---

## Bước 1 — Cấu hình `Web.config` chuẩn Giáo Trình (`P0`)

**File:** `Web.config`

1. Thêm `<appSettings>` khai báo `UnobtrusiveValidationMode = None` (bắt buộc để ASP.NET Validation Controls chạy không lỗi jQuery):
   ```xml
   <appSettings>
     <add key="ValidationSettings:UnobtrusiveValidationMode" value="None" />
   </appSettings>
   ```
2. *(Khi triển khai Bước 3)* Bổ sung `<authentication mode="Forms">` trỏ tới `~/Account/Login.aspx`, giữ nguyên `timeout="30"`, `HttpOnly` cookie.
3. **Kiểm tra:** Chạy lại `http://localhost:8080/` xác nhận không lỗi cấu hình.

---

## Bước 2 — Bổ sung `ASP.NET Validation Controls` — Chương 4 (`P0`)

Giữ nguyên toàn bộ kiểm tra server-side hiện có (bảo vệ 2 lớp: **Client + Server**), và bổ sung thêm các Validator + `ValidationGroup` + `if (!Page.IsValid) return;` trên các form chính:

| Trang | Validators cần bổ sung |
|---|---|
| `Account/Login.aspx` | `RequiredFieldValidator` (Email, Mật khẩu), `RegularExpressionValidator` (định dạng email), `ValidationSummary` |
| `Account/Register.aspx` | `RequiredFieldValidator` (Họ tên, Email, Mật khẩu), `RegularExpressionValidator` (email + độ dài mật khẩu ≥ 8) |
| `Account/ChangePassword.aspx` | `RequiredFieldValidator`, `CompareValidator` (mật khẩu mới = nhập lại) |
| `Admin/PlanAdd.aspx` & `Admin/PlanDetail.aspx` | `RequiredFieldValidator` (Tên gói, Giá gốc), `RangeValidator` (Sale `0–90`, CPU/RAM/SSD/GPU `>= 0`) |
| `Admin/NodeAdd.aspx` | `RequiredFieldValidator` (Tên node), `RangeValidator` (CPU/RAM/SSD/GPU `>= 0`) |
| `Admin/Coupons.aspx` | `RequiredFieldValidator` (Mã, Ngày hết hạn), `RangeValidator` (Giảm `1–100`, `MaxUses >= 1`) |
| `Customer/Profile.aspx`, `Admin/Profile.aspx`, `Tech/Profile.aspx` | `RequiredFieldValidator` (Họ tên), `RegularExpressionValidator` (SĐT) |
| `Customer/Support.aspx` & `Customer/Chat.aspx` | `RequiredFieldValidator` (Tiêu đề / Nội dung) |

**Quy tắc bắt buộc khi gắn Validator:**
- Đặt đúng tiền tố ID theo giáo trình: `rfv...`, `rev...`, `rv...`, `cv...`, `valSummary...`.
- Gắn cùng `ValidationGroup="..."` lên cả Validator lẫn nút Submit tương ứng (tránh chặn các nút khác trên cùng trang như `Đăng xuất`, `Hủy`, `Tìm kiếm`).
- Trong code-behind của nút Submit, thêm dòng đầu tiên:
  ```csharp
  if (!Page.IsValid) return;
  ```
- Thêm `CssClass="field-err"` và style chữ đỏ mảnh gọn trong `Content/site.css`.

---

## Bước 3 — Tích hợp `Entity Framework 6` & `LINQ to Entities` — Chương 7 (`P0`)

> **Lưu ý kiến trúc:** Giữ nguyên **`ProvisioningService.cs`** và **`WalletService.cs`** dùng transaction ADO.NET (`UPDLOCK`, `IdempotencyKey`) để **không đánh mất tính nguyên tử tiền tệ**. Chỉ bổ sung EF6/LINQ cho **tầng mô hình dữ liệu & các màn hình CRUD/tra cứu/tìm kiếm/phân trang** — cách này vừa **đáp ứng 100% Chương 7**, vừa **có điểm cộng cực lớn khi vấn đáp** vì biết chọn công cụ đúng bài toán.

### Các bước thực hiện:
1. **Cài gói EF6** (trên Visual Studio: `Tools → NuGet Package Manager` → cài `EntityFramework` `6.4.4` hoặc `6.5.1`).
2. **Tạo `App_Code/CloudCampusDbContext.cs`** (Code First map vào đúng các bảng SQL Server đã có, **không** chạy auto-migration ghi đè schema):
   - Khai báo `Database.SetInitializer<CloudCampusDbContext>(null);`
   - Tạo các entity có Data Annotations chuẩn giáo trình (`[Table]`, `[Key]`, `[Required]`, `[StringLength]`, `[ForeignKey]`): `Plan`, `Node`, `User`, `Role`, `VirtualMachine`, `Invoice`, `Coupon`, `SupportTicket`, `ChatThread`, `ChatMessage`.
3. **Áp dụng LINQ to Entities** (`using (var db = new CloudCampusDbContext()) { ... .ToList(); }`) cho các chức năng điển hình để demo với giảng viên:
   - `Compare.aspx.cs`: lọc & sắp xếp gói bằng LINQ (`Where`, `OrderBy`, `ToList`).
   - `Admin/Users.aspx.cs`: tìm kiếm, lọc vai trò/trạng thái, phân trang `.Skip(...).Take(25).ToList()`.
   - `Tech/Plans.aspx.cs`: đọc danh sách gói kèm đếm máy đang chạy bằng LINQ projection (`.Select(p => new { ... })`).
   - `Admin/Reports.aspx.cs`: thống kê top gói được thuê nhiều nhất bằng LINQ `GroupBy`.
4. **Kiểm chứng:** Cả 2 lớp EF6 và ADO.NET dùng chung chuỗi kết nối `CloudCampusDb` trong `Web.config`.

---

## Bước 4 — Bổ sung `Forms Authentication` (`P1`)

1. Khai báo trong `Web.config` (`<system.web>`):
   ```xml
   <authentication mode="Forms">
     <forms loginUrl="~/Account/Login.aspx" timeout="30" slidingExpiration="true"
            requireSSL="false" cookieless="UseCookies" />
   </authentication>
   ```
   *(Khi triển khai HTTPS thật thì đổi `requireSSL="true"`.)*
2. Trong `Account/Login.aspx.cs`: sau khi xác thực PBKDF2 thành công, gọi thêm:
   ```csharp
   System.Web.Security.FormsAuthentication.SetAuthCookie(email, false);
   ```
3. Trong `AuthHelper.SignOut()`: gọi thêm `FormsAuthentication.SignOut();` trước khi `Session.Abandon()`.
4. Vẫn giữ nguyên kiểm tra `AuthHelper.RequireRole(...)` dựa trên `Session` ở server-side.
5. **Kiểm tra:** Vào `/Admin/Dashboard.aspx` khi chưa đăng nhập → bị chuyển về `/Account/Login.aspx?ReturnUrl=...`.

---

## Bước 5 — Rà soát `CodeFile` vs `CodeBehind` (`P2` — Tùy chọn)

- **Hiện tại:** Project là **Web Site Project** (không có `.sln`/`.csproj`, dùng `CodeFile=`). Trên Visual Studio mở bằng **File → Open → Web Site...**.
- **Chỉ chuyển sang Web Application Project (`.sln`/`.csproj` + `CodeBehind=`) nếu giảng viên bắt buộc nộp file `.sln`**, vì chuyển đổi sẽ cần sinh lại `.designer.cs` cho toàn bộ 52 trang `.aspx` và có rủi ro phát sinh lỗi namespace.
- **Cách kiểm chứng trước khi quyết định:** Hỏi cô Trần Kim Hương: *"Em mở bằng File → Open → Web Site và biên dịch bằng IIS Express / aspnet_compiler được không, hay bắt buộc file `.sln`?"*

---

## Bước 6 — Hoàn thiện Báo cáo & Hồ sơ Nộp bài theo `IN4309N` (`P1`)

1. Kiểm tra lại cấu trúc báo cáo trong `docs/`:
   - Đủ **3 phần / 2 chương** theo đúng quy định `IN4309N`.
   - Trang bìa ghi **Khoa Công nghệ và Kỹ thuật** (ĐH Đồng Tháp).
   - Có **PDM (sơ đồ quan hệ dữ liệu)**, mô tả **ràng buộc toàn vẹn** (`CHECK`, `FK`, `UNIQUE`), **Diagram** và tệp **`Database/CloudCampus.sql`** chạy lại nhiều lần không lỗi (idempotent).
2. Bổ sung mục **Bảng đối chiếu Công nghệ** trong báo cáo, giải thích rõ:
   - HTML5 / CSS3 / JS thuần, ASP.NET Web Forms (.NET 4.8.1), Master Page, UserControl (`.ascx`), Server Controls, Validation Controls, Data Controls, FileUpload, Session/ViewState, Forms Authentication, EF6/LINQ, SQL Server, Git/GitHub.
   - Lý do kỹ thuật giữ **ADO.NET Transaction (`UPDLOCK` + `IdempotencyKey`)** cho luồng tiền tệ `ProvisioningService` / `WalletService`.
3. Chụp **bộ ảnh màn hình thật** từ `http://localhost:8080/` (Trang chủ có logo mới, Đăng nhập, Thẻ gói Tháng/Năm/Sale, Giỏ hàng, Máy của tôi, Chi tiết máy + biểu đồ CPU, Chat hỗ trợ + phân công tối ưu, Admin Dashboard + CMD AuditLogs, Monitoring 3 sơ đồ, Reports Biểu đồ/Excel/In, Tech Orders/Hoàn tiền).
4. **Kịch bản đóng gói nộp bài:**
   - Clean `Uploads/` (chỉ giữ `.gitkeep`).
   - Kiểm tra chạy `Database/CloudCampus.sql` **2 lần liên tiếp** trên SQL Server sạch.
   - Chạy `aspnet_compiler.exe` → **Exit code 0**.

---

## Checklist Xác Nhận Hoàn Thành

- [ ] **Bước 1:** `Web.config` có `ValidationSettings:UnobtrusiveValidationMode = None`.
- [ ] **Bước 2:** Toàn bộ form chính có `Validation Controls` + `ValidationGroup` + `if (!Page.IsValid) return;`.
- [ ] **Bước 3:** Cài EF6 + `CloudCampusDbContext` + áp dụng LINQ trên các trang tra cứu/so sánh/phân trang/báo cáo (vẫn giữ transaction ADO.NET cho luồng tiền).
- [ ] **Bước 4:** Cấu hình `Forms Authentication` song song `AuthHelper.RequireRole(...)`.
- [ ] **Bước 5:** Chốt với giảng viên có cần chuyển `Web Site Project` → `.sln` (`CodeBehind=`) hay không.
- [ ] **Bước 6:** Báo cáo 3 phần/2 chương + PDM + `CloudCampus.sql` idempotent + ảnh thật + `aspnet_compiler.exe` Exit code 0.
- [ ] **Test E2E:** Đăng nhập đủ 3 vai trò (`Admin`, `Technician`, `Customer`), test validate sai trên client & server, test EF6/LINQ query, test thuê/gia hạn/hủy/hoàn tiền/chat hỗ trợ.
