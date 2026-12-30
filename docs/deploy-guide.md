# Hướng dẫn Docker, CI/CD & Deploy — CloudCampus

## 1. Chạy bằng Docker (Windows Containers)

Vì CloudCampus chạy trên **ASP.NET Web Forms (.NET Framework 4.8.1)**, cần chuyển Docker Desktop sang chế độ **Windows Containers** (*Switch to Windows containers*).

SQL Server chạy trên máy host, container nối qua `host.docker.internal`
bằng **SQL authentication**. Trong container, `.\SQLEXPRESS` là chính
container và Integrated Security của host không tự thành danh tính trong
container, nên hai cách đó không dùng được cho Docker.

Chuẩn bị trên SQL Server của host:

1. Bật **Mixed Mode** (SQL Server and Windows Authentication), tạo SQL
   login riêng (ví dụ `cloudcampus_app`) chỉ có quyền trên database
   `CloudCampus` (`db_datareader` + `db_datawriter`).
2. Bật **TCP/IP** cho instance trong SQL Server Configuration Manager,
   đặt cổng TCP tĩnh (mặc định 1433; SQLEXPRESS thường dùng cổng động,
   phải đặt cổng tĩnh rồi dùng cổng đó trong chuỗi kết nối) và mở
   firewall Windows cho cổng này.
3. Chạy `Database/CloudCampus.sql` trong SSMS, bảng đối chiếu đủ 16 dòng `OK`.

```powershell
# 1. Tạo file .env từ mẫu, sửa mật khẩu SQL login trong .env (không commit .env)
Copy-Item .env.example .env

# 2. Build & khởi chạy container IIS + .NET 4.8
docker compose up -d --build

# 3. Truy cập
# http://localhost:8080/
```

`docker-compose.yml` truyền `CLOUDCAMPUS_DB_CONNECTION` từ `.env` vào
container; `App_Code/DataAccess.cs` ưu tiên biến môi trường này trước
`Web.config` (dev/IIS Express không đặt biến thì dùng `Web.config` như cũ).
Container tự động chạy `aspnet_compiler.exe` khi build và tích hợp
`HEALTHCHECK` kiểm tra `/Status.aspx` mỗi 30 giây.

## 2. CI/CD tự động với GitHub Actions

File workflow nằm tại `.github/workflows/ci-cd.yml`:

- **CI (`build-and-verify`)** — chạy tự động trên mọi `push` và `pull_request` vào `main`:
  1. Biên dịch toàn bộ Web Site bằng `aspnet_compiler.exe` (.NET 4.8).
  2. Chạy `Database/CloudCampus.sql` **2 lần liên tiếp** trên SQL Server
     LocalDB; sau **mỗi lần** assert bảng đối chiếu đủ **16 dòng `OK`** và
     không có dòng `THIẾU`, thiếu là CI fail kèm output SQL.
  3. Đóng gói hai artifact:
     - `CloudCampus-release.zip` — deploy trực tiếp IIS/Azure, loại
       `Database/`, `Dockerfile`, `docker-compose.yml`, `README.md`,
       `.env.example`, `docs/` và dữ liệu `Uploads/`.
     - `CloudCampus-submission.zip` — bản nộp bài riêng gồm source,
       `Database/CloudCampus.sql`, báo cáo/slide trong `docs/`.
- **CD (`deploy-azure`)** — chạy khi push tag `v*` (vd: `git tag v1.0.0 && git push origin v1.0.0`) hoặc bấm tay **Run workflow**:
  - Tự động deploy `CloudCampus-release.zip` lên Azure App Service (Windows) nếu đã cấu hình secret `AZURE_WEBAPP_PUBLISH_PROFILE`.

## 3. Deploy 1 chạm lên Windows Server IIS

Mở PowerShell với quyền **Administrator** trên máy chủ Windows:

```powershell
.\Scripts\deploy-iis.ps1 -SqlServer ".\SQLEXPRESS" -SiteName "CloudCampus" -Port 8080
```

Script tự động biên dịch kiểm chứng, nâng cấp CSDL idempotent (assert đủ
16 dòng `OK`), đồng bộ phần chạy trực tiếp vào `C:\inetpub\CloudCampus`,
cập nhật connection string trong `Web.config` **tại thư mục đích** theo
`-SqlServer`/`-SqlDatabase`, đặt `compilation debug="false"` và
`customErrors mode="On"`, phân quyền ghi `Uploads`, tạo AppPool .NET 4.0
+ IIS Website, cấp quyền SQL tối thiểu (`db_datareader`/`db_datawriter`,
idempotent) cho AppPool identity `IIS APPPOOL\<SiteName>` và kiểm tra
`Status.aspx` HTTP 200.

Script không chứa secret (Integrated Security). Nếu SQL Server ở máy khác
không cùng domain, chạy thêm `-SkipSqlAppPoolGrant` và tự cấp quyền cho
tài khoản dịch vụ hoặc đổi connection string đích sang SQL login riêng.
