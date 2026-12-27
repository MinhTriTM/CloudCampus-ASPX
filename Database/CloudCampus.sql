/* ============================================================
   CloudCampus - ASP.NET Web Forms 4.8.1 + SQL Server
   Chạy toàn bộ file này trong SSMS để tạo database + dữ liệu mẫu.
   IDEMPOTENT: chạy lại nhiều lần không lỗi, KHÔNG xóa dữ liệu cũ —
   bảng/cột/index/dữ liệu mẫu nào đã có thì bỏ qua, thiếu thì bổ sung.
   Dùng chung một file này cho cài mới lẫn nâng cấp DB cũ.
   Tài khoản mẫu (BẮT BUỘC đổi mật khẩu sau khi demo):
     admin@cloudcampus.local / Admin@123  (Admin)
     tech@cloudcampus.local  / Tech@123   (Technician)
     user@cloudcampus.local  / User@123   (Customer)
   Mật khẩu lưu dạng hash PBKDF2 (iterations.salt.hash), xem
   Scripts/TaoHashMatKhau.ps1 để tạo hash mới.
   ============================================================ */
IF DB_ID('CloudCampus') IS NULL CREATE DATABASE CloudCampus;
GO
USE CloudCampus;
GO


IF OBJECT_ID('dbo.Roles', 'U') IS NULL
BEGIN
    CREATE TABLE Roles (
        RoleId INT IDENTITY(1,1) PRIMARY KEY,
        Name NVARCHAR(50) NOT NULL UNIQUE
    );
END

IF OBJECT_ID('dbo.Users', 'U') IS NULL
BEGIN
    CREATE TABLE Users (
        UserId INT IDENTITY(1,1) PRIMARY KEY,
        RoleId INT NOT NULL REFERENCES Roles(RoleId),
        FullName NVARCHAR(100) NOT NULL,
        Phone NVARCHAR(20) NULL,
        Email NVARCHAR(150) NOT NULL UNIQUE,
        PasswordHash NVARCHAR(300) NOT NULL,
        FailedLoginCount INT NOT NULL DEFAULT 0,
        LockedUntil DATETIME NULL,
        IsActive BIT NOT NULL DEFAULT 1,
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
        /* Người giới thiệu (mã ?ref= khi đăng ký); NULL nếu đăng ký trực tiếp. */
        ReferredByUserId INT NULL REFERENCES Users(UserId)
    );
END


/* Cột bổ sung cho DB cũ (chạy lại không lỗi) */
IF COL_LENGTH('dbo.Users', 'Phone') IS NULL
    ALTER TABLE Users ADD Phone NVARCHAR(20) NULL;
IF COL_LENGTH('dbo.Users', 'ReferredByUserId') IS NULL
    ALTER TABLE Users ADD ReferredByUserId INT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys
               WHERE parent_object_id = OBJECT_ID('dbo.Users')
                 AND referenced_object_id = OBJECT_ID('dbo.Users'))
   AND COL_LENGTH('dbo.Users', 'ReferredByUserId') IS NOT NULL
    ALTER TABLE Users ADD CONSTRAINT FK_Users_ReferredBy
        FOREIGN KEY (ReferredByUserId) REFERENCES Users(UserId);
IF OBJECT_ID('dbo.Plans', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.Plans', 'PricePerHour') IS NULL
    ALTER TABLE Plans ADD PricePerHour DECIMAL(18,0) NOT NULL DEFAULT 0;
GO

/* API key của khách hàng: chỉ lưu SHA-256 hex của key gốc (KeyHash),
   Prefix chỉ để nhận diện trên giao diện; key gốc không khôi phục được. */
IF OBJECT_ID('dbo.ApiKeys', 'U') IS NULL
BEGIN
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
END
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ApiKeys_UserId_IsActive' AND object_id = OBJECT_ID('dbo.ApiKeys'))
    CREATE INDEX IX_ApiKeys_UserId_IsActive ON ApiKeys(UserId, IsActive);

IF OBJECT_ID('dbo.Plans', 'U') IS NULL
BEGIN
    CREATE TABLE Plans (
        PlanId INT IDENTITY(1,1) PRIMARY KEY,
        Name NVARCHAR(100) NOT NULL,
        Category NVARCHAR(30) NOT NULL CHECK (Category IN ('VPS','GPU','Storage','API')),
        CpuCores INT NOT NULL DEFAULT 0 CHECK (CpuCores >= 0),
        RamGb INT NOT NULL DEFAULT 0 CHECK (RamGb >= 0),
        SsdGb INT NOT NULL DEFAULT 0 CHECK (SsdGb >= 0),
        GpuCount INT NOT NULL DEFAULT 0 CHECK (GpuCount >= 0),
        PricePerHour DECIMAL(18,0) NOT NULL DEFAULT 0 CHECK (PricePerHour >= 0),
        PricePerMonth DECIMAL(18,0) NOT NULL CHECK (PricePerMonth >= 0),
        Description NVARCHAR(500) NULL,
        IsActive BIT NOT NULL DEFAULT 1
    );
END

IF OBJECT_ID('dbo.Nodes', 'U') IS NULL
BEGIN
    CREATE TABLE Nodes (
        NodeId INT IDENTITY(1,1) PRIMARY KEY,
        Name NVARCHAR(100) NOT NULL,
        Location NVARCHAR(100) NULL,
        CpuTotal INT NOT NULL CHECK (CpuTotal >= 0),
        CpuUsed INT NOT NULL DEFAULT 0 CHECK (CpuUsed >= 0),
        RamTotalGb INT NOT NULL CHECK (RamTotalGb >= 0),
        RamUsedGb INT NOT NULL DEFAULT 0 CHECK (RamUsedGb >= 0),
        SsdTotalGb INT NOT NULL CHECK (SsdTotalGb >= 0),
        SsdUsedGb INT NOT NULL DEFAULT 0 CHECK (SsdUsedGb >= 0),
        GpuTotal INT NOT NULL DEFAULT 0 CHECK (GpuTotal >= 0),
        GpuUsed INT NOT NULL DEFAULT 0 CHECK (GpuUsed >= 0),
        IsActive BIT NOT NULL DEFAULT 1,
        CONSTRAINT CK_Nodes_Cpu CHECK (CpuUsed <= CpuTotal),
        CONSTRAINT CK_Nodes_Ram CHECK (RamUsedGb <= RamTotalGb),
        CONSTRAINT CK_Nodes_Ssd CHECK (SsdUsedGb <= SsdTotalGb),
        CONSTRAINT CK_Nodes_Gpu CHECK (GpuUsed <= GpuTotal)
    );
END

IF OBJECT_ID('dbo.Wallets', 'U') IS NULL
BEGIN
    CREATE TABLE Wallets (
        WalletId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL UNIQUE REFERENCES Users(UserId),
        Balance DECIMAL(18,0) NOT NULL DEFAULT 0 CHECK (Balance >= 0)
    );
END

IF OBJECT_ID('dbo.VirtualMachines', 'U') IS NULL
BEGIN
    CREATE TABLE VirtualMachines (
        VmId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL REFERENCES Users(UserId),
        PlanId INT NOT NULL REFERENCES Plans(PlanId),
        NodeId INT NOT NULL REFERENCES Nodes(NodeId),
        OsName NVARCHAR(50) NOT NULL DEFAULT 'Ubuntu 22.04',
        IpAddress NVARCHAR(50) NULL,
        Status NVARCHAR(20) NOT NULL DEFAULT 'Running'
            CHECK (Status IN ('Running','Stopped','Suspended','Cancelled')),
        StartAt DATETIME NOT NULL DEFAULT GETDATE(),
        ExpireAt DATETIME NOT NULL
    );
END

/* Ảnh chụp trạng thái máy ảo (mô phỏng): chỉ ghi siêu dữ liệu,
   không sao lưu đĩa thật. Xóa máy/hủy máy không tự xóa snapshot. */
IF OBJECT_ID('dbo.Snapshots', 'U') IS NULL
BEGIN
    CREATE TABLE Snapshots (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
        Name NVARCHAR(100) NOT NULL,
        SizeGB DECIMAL(10,2) NOT NULL CHECK (SizeGB > 0),
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Snapshots_VmId_CreatedAt' AND object_id = OBJECT_ID('dbo.Snapshots'))
    CREATE INDEX IX_Snapshots_VmId_CreatedAt ON Snapshots(VmId, CreatedAt DESC);

/* Quy tắc tường lửa theo máy (mô phỏng): chỉ ghi cấu hình,
   chưa áp lên firewall thật của máy chủ. */
IF OBJECT_ID('dbo.FirewallRules', 'U') IS NULL
BEGIN
    CREATE TABLE FirewallRules (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
        Port INT NOT NULL CHECK (Port BETWEEN 1 AND 65535),
        Protocol NVARCHAR(10) NOT NULL CHECK (Protocol IN ('TCP','UDP')),
        Action NVARCHAR(10) NOT NULL CHECK (Action IN ('Allow','Deny')),
        SourceIp NVARCHAR(45) NOT NULL,
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_FirewallRules_VmId' AND object_id = OBJECT_ID('dbo.FirewallRules'))
    CREATE INDEX IX_FirewallRules_VmId ON FirewallRules(VmId, Port);

/* Cài đặt hệ thống mô phỏng (Admin/SystemSettings.aspx):
   bảo trì, % giảm giá theo kỳ, thưởng giới thiệu. */
IF OBJECT_ID('dbo.Settings', 'U') IS NULL
BEGIN
    CREATE TABLE Settings (
        [Key] NVARCHAR(100) NOT NULL PRIMARY KEY,
        [Value] NVARCHAR(500) NOT NULL
    );
END

IF OBJECT_ID('dbo.Transactions', 'U') IS NULL
BEGIN
    CREATE TABLE Transactions (
        TransactionId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL REFERENCES Users(UserId),
        Type NVARCHAR(30) NOT NULL,
        Amount DECIMAL(18,0) NOT NULL,
        Note NVARCHAR(300) NULL,
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END

IF OBJECT_ID('dbo.Invoices', 'U') IS NULL
BEGIN
    CREATE TABLE Invoices (
        InvoiceId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL REFERENCES Users(UserId),
        VmId INT NULL REFERENCES VirtualMachines(VmId),
        Amount DECIMAL(18,0) NOT NULL,
        DiscountPercent INT NOT NULL DEFAULT 0 CHECK (DiscountPercent BETWEEN 0 AND 100),
        Status NVARCHAR(20) NOT NULL DEFAULT 'Paid' CHECK (Status IN ('Paid','Unpaid','Refunded')),
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END

IF OBJECT_ID('dbo.Coupons', 'U') IS NULL
BEGIN
    CREATE TABLE Coupons (
        CouponId INT IDENTITY(1,1) PRIMARY KEY,
        Code NVARCHAR(50) NOT NULL UNIQUE,
        DiscountPercent INT NOT NULL CHECK (DiscountPercent BETWEEN 1 AND 100),
        PlanId INT NULL REFERENCES Plans(PlanId),
        MaxUses INT NOT NULL DEFAULT 100 CHECK (MaxUses > 0),
        UsedCount INT NOT NULL DEFAULT 0 CHECK (UsedCount >= 0),
        ExpiresAt DATETIME NOT NULL,
        IsActive BIT NOT NULL DEFAULT 1
    );
END

IF OBJECT_ID('dbo.UsageLogs', 'U') IS NULL
BEGIN
    CREATE TABLE UsageLogs (
        UsageId INT IDENTITY(1,1) PRIMARY KEY,
        VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
        CpuPercent INT NOT NULL DEFAULT 0 CHECK (CpuPercent BETWEEN 0 AND 100),
        RamPercent INT NOT NULL DEFAULT 0 CHECK (RamPercent BETWEEN 0 AND 100),
        BandwidthMb BIGINT NOT NULL DEFAULT 0,
        RecordedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END

IF OBJECT_ID('dbo.SupportTickets', 'U') IS NULL
BEGIN
    CREATE TABLE SupportTickets (
        TicketId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL REFERENCES Users(UserId),
        VmId INT NULL REFERENCES VirtualMachines(VmId),
        Title NVARCHAR(200) NOT NULL,
        Content NVARCHAR(2000) NOT NULL,
        Status NVARCHAR(20) NOT NULL DEFAULT 'Open'
            CHECK (Status IN ('Open','InProgress','Resolved','Closed')),
        AssignedTo INT NULL REFERENCES Users(UserId),
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
        UpdatedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END

IF OBJECT_ID('dbo.AuditLogs', 'U') IS NULL
BEGIN
    CREATE TABLE AuditLogs (
        AuditId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NULL REFERENCES Users(UserId),
        Action NVARCHAR(100) NOT NULL,
        Detail NVARCHAR(500) NULL,
        IpAddress NVARCHAR(50) NULL,
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
    );
END
GO

/* ---------- Dữ liệu mẫu (chỉ chèn khi chưa có) ---------- */
INSERT INTO Roles(Name)
SELECT v.Name FROM (VALUES ('Admin'), ('Technician'), ('Customer')) AS v(Name)
WHERE NOT EXISTS (SELECT 1 FROM Roles r WHERE r.Name = v.Name);

INSERT INTO Users(RoleId, FullName, Email, PasswordHash)
SELECT r.RoleId, v.FullName, v.Email, v.PasswordHash
FROM (VALUES
    ('Admin', N'Quản trị viên', 'admin@cloudcampus.local',
     '100000.ctjCVBgf6d5kXSw5qsRIlg==.AE0qGgvJoGnvpNoee4Oa50JpjfrTNNbOKQzO5qUMfZw='),
    ('Technician', N'Kỹ thuật viên', 'tech@cloudcampus.local',
     '100000.8ReVGi3I8jeAMW8EFF3a4g==.Uzhgv/Db97kXLylg12KnZuaFjDwuFeR9XUWGXcpqdUg='),
    ('Customer', N'Sinh viên mẫu', 'user@cloudcampus.local',
     '100000.ayrGz/rgPpmSNcRcQ/quAw==.s5W42g5o7Mdf0voCveG46hkK9a4qspM9fG7IceIa8wI=')
) AS v(RoleName, FullName, Email, PasswordHash)
JOIN Roles r ON r.Name = v.RoleName
WHERE NOT EXISTS (SELECT 1 FROM Users u WHERE u.Email = v.Email);

INSERT INTO Wallets(UserId, Balance)
SELECT u.UserId, CASE WHEN u.Email = 'user@cloudcampus.local' THEN 500000 ELSE 0 END
FROM Users u
WHERE NOT EXISTS (SELECT 1 FROM Wallets w WHERE w.UserId = u.UserId);

INSERT INTO Plans(Name, Category, CpuCores, RamGb, SsdGb, GpuCount, PricePerHour, PricePerMonth, Description)
SELECT v.Name, v.Category, v.CpuCores, v.RamGb, v.SsdGb, v.GpuCount, v.PricePerHour, v.PricePerMonth, v.Description
FROM (VALUES
    (N'VPS Sinh viên S', 'VPS', 2, 4, 40, 0, 300, 99000, N'Làm bài tập, chạy web nhỏ, học Linux'),
    (N'VPS Sinh viên M', 'VPS', 4, 8, 80, 0, 600, 189000, N'Đồ án nhóm, database, Docker cơ bản'),
    (N'VPS Pro L', 'VPS', 8, 16, 160, 0, 1200, 359000, N'Chạy nhiều dịch vụ, CI/CD'),
    (N'GPU Train AI T4', 'GPU', 4, 16, 100, 1, 8000, 2900000, N'Train YOLO/LLM nhỏ theo giờ, tính tiền linh hoạt'),
    (N'GPU Train AI A10', 'GPU', 8, 32, 200, 1, 15000, 5400000, N'Fine-tune model lớn hơn, batch size cao'),
    (N'Lưu trữ 500GB', 'Storage', 0, 0, 500, 0, 100, 49000, N'Backup dataset, ảnh, tài liệu đồ án'),
    (N'Gói API AI 1M token', 'API', 0, 0, 0, 0, 0, 149000, N'API LLM cho ứng dụng sinh viên')
) AS v(Name, Category, CpuCores, RamGb, SsdGb, GpuCount, PricePerHour, PricePerMonth, Description)
WHERE NOT EXISTS (SELECT 1 FROM Plans p WHERE p.Name = v.Name);

INSERT INTO Nodes(Name, Location, CpuTotal, RamTotalGb, SsdTotalGb, GpuTotal)
SELECT v.Name, v.Location, v.CpuTotal, v.RamTotalGb, v.SsdTotalGb, v.GpuTotal
FROM (VALUES
    (N'Node Đồng Tháp 01', N'Phòng lab trường', 64, 256, 4000, 4),
    (N'Node Cần Thơ 01', N'Trung tâm dữ liệu thuê', 128, 512, 8000, 8)
) AS v(Name, Location, CpuTotal, RamTotalGb, SsdTotalGb, GpuTotal)
WHERE NOT EXISTS (SELECT 1 FROM Nodes n WHERE n.Name = v.Name);

INSERT INTO Settings([Key], [Value])
SELECT v.[Key], v.[Value]
FROM (VALUES
    ('maintenance_mode', '0'),
    ('maintenance_message', N'Hệ thống đang bảo trì theo kế hoạch. Máy ảo hiện tại vẫn hoạt động; vui lòng quay lại sau ít phút.'),
    ('term_discount_3m', '5'),
    ('term_discount_6m', '10'),
    ('term_discount_12m', '15'),
    ('referral_reward', '20000')
) AS v([Key], [Value])
WHERE NOT EXISTS (SELECT 1 FROM Settings st WHERE st.[Key] = v.[Key]);

INSERT INTO Coupons(Code, DiscountPercent, PlanId, MaxUses, ExpiresAt)
SELECT 'SINHVIEN20', 20, NULL, 200, DATEADD(MONTH, 3, GETDATE())
WHERE NOT EXISTS (SELECT 1 FROM Coupons WHERE Code = 'SINHVIEN20');

INSERT INTO Coupons(Code, DiscountPercent, PlanId, MaxUses, ExpiresAt)
SELECT 'GPU10', 10, p.PlanId, 50, DATEADD(MONTH, 1, GETDATE())
FROM Plans p WHERE p.Name = N'GPU Train AI T4'
  AND NOT EXISTS (SELECT 1 FROM Coupons WHERE Code = 'GPU10');
GO

/* ---------- Đối chiếu đủ 16 bảng ---------- */
SELECT t.TableName,
       CASE WHEN OBJECT_ID('dbo.' + t.TableName, 'U') IS NOT NULL
            THEN N'OK' ELSE N'THIẾU' END AS TrangThai
FROM (VALUES
    ('Roles'), ('Users'), ('ApiKeys'), ('Plans'), ('Nodes'), ('Wallets'),
    ('VirtualMachines'), ('Snapshots'), ('FirewallRules'), ('Settings'),
    ('Transactions'), ('Invoices'), ('Coupons'), ('UsageLogs'),
    ('SupportTickets'), ('AuditLogs')
) AS t(TableName);
GO
PRINT N'CloudCampus database sẵn sàng (script idempotent, chạy lại không xóa dữ liệu).';
