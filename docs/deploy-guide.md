# Hướng dẫn Docker, CI/CD & Deploy — CloudCampus

## 1. Chạy bằng Docker (Windows Containers)

Vì CloudCampus chạy trên **ASP.NET Web Forms (.NET Framework 4.8.1)**, cần chuyển Docker Desktop sang chế độ **Windows Containers** (*Switch to Windows containers*).

```powershell
# 1. Tạo file .env từ mẫu
Copy-Item .env.example .env

# 2. Build & khởi chạy container IIS + .NET 4.8
docker compose up -d --build

# 3. Truy cập
# http://localhost:8080/
```

Container tự động chạy `aspnet_compiler.exe` khi build và tích hợp `HEALTHCHECK` kiểm tra `/Status.aspx` mỗi 30 giây.

> Lưu ý DB: trong container, `.\SQLEXPRESS` là chính container, không phải máy host. Đặt `CLOUDCAMPUS_DB_CONNECTION` trong `.env` trỏ tới `host.docker.internal\SQLEXPRESS` hoặc SQL Server truy cập được từ container. `Integrated Security=True` dùng identity của container/AppPool, không tự thành tài khoản Windows của host; nếu SQL Server không cấp quyền cho identity đó, hãy dùng SQL login riêng cho môi trường deploy và không commit mật khẩu.

## 2. CI/CD tự động với GitHub Actions

File workflow nằm tại `.github/workflows/ci-cd.yml`:

- **CI (`build-and-verify`)** — chạy tự động trên mọi `push` và `pull_request` vào `main`:
  1. Biên dịch toàn bộ Web Site bằng `aspnet_compiler.exe` (.NET 4.8).
  2. Chạy `Database/CloudCampus.sql` **2 lần liên tiếp** trên SQL Server LocalDB để xác nhận 16/16 bảng `OK` và tính idempotent.
  3. Đóng gói `CloudCampus-release.zip` và tải lên GitHub Actions Artifacts.
- **CD (`deploy-azure`)** — chạy khi push tag `v*` (vd: `git tag v1.0.0 && git push origin v1.0.0`) hoặc bấm tay **Run workflow**:
  - Tự động deploy `CloudCampus-release.zip` lên Azure App Service (Windows) nếu đã cấu hình secret `AZURE_WEBAPP_PUBLISH_PROFILE`.

## 3. Deploy 1 chạm lên Windows Server IIS

Mở PowerShell với quyền **Administrator** trên máy chủ Windows:

```powershell
.\Scripts\deploy-iis.ps1 -SqlServer ".\SQLEXPRESS" -SiteName "CloudCampus" -Port 8080
```

Script tự động biên dịch kiểm chứng, nâng cấp CSDL idempotent, đồng bộ mã nguồn vào `C:\inetpub\CloudCampus`, phân quyền ghi `Uploads`, tạo AppPool .NET 4.0 + IIS Website và kiểm tra HTTP 200.
