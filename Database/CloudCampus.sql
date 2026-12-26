/* ============================================================
   CloudCampus - ASP.NET Web Forms 4.8.1 + SQL Server
   Chạy toàn bộ file này trong SSMS để tạo database + dữ liệu mẫu.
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

IF OBJECT_ID('FirewallRules') IS NOT NULL DROP TABLE FirewallRules;
IF OBJECT_ID('Settings') IS NOT NULL DROP TABLE Settings;
IF OBJECT_ID('Snapshots') IS NOT NULL DROP TABLE Snapshots;
IF OBJECT_ID('ApiKeys') IS NOT NULL DROP TABLE ApiKeys;
IF OBJECT_ID('AuditLogs') IS NOT NULL DROP TABLE AuditLogs;
IF OBJECT_ID('UsageLogs') IS NOT NULL DROP TABLE UsageLogs;
IF OBJECT_ID('SupportTickets') IS NOT NULL DROP TABLE SupportTickets;
IF OBJECT_ID('Invoices') IS NOT NULL DROP TABLE Invoices;
IF OBJECT_ID('Transactions') IS NOT NULL DROP TABLE Transactions;
IF OBJECT_ID('Coupons') IS NOT NULL DROP TABLE Coupons;
IF OBJECT_ID('VirtualMachines') IS NOT NULL DROP TABLE VirtualMachines;
IF OBJECT_ID('Wallets') IS NOT NULL DROP TABLE Wallets;
IF OBJECT_ID('Nodes') IS NOT NULL DROP TABLE Nodes;
IF OBJECT_ID('Plans') IS NOT NULL DROP TABLE Plans;
IF OBJECT_ID('Users') IS NOT NULL DROP TABLE Users;
IF OBJECT_ID('Roles') IS NOT NULL DROP TABLE Roles;
GO

CREATE TABLE Roles (
    RoleId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL UNIQUE
);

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

/* API key của khách hàng: chỉ lưu SHA-256 hex của key gốc (KeyHash),
   Prefix chỉ để nhận diện trên giao diện; key gốc không khôi phục được. */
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

CREATE TABLE Wallets (
    WalletId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL UNIQUE REFERENCES Users(UserId),
    Balance DECIMAL(18,0) NOT NULL DEFAULT 0 CHECK (Balance >= 0)
);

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

/* Ảnh chụp trạng thái máy ảo (mô phỏng): chỉ ghi siêu dữ liệu,
   không sao lưu đĩa thật. Xóa máy/hủy máy không tự xóa snapshot. */
CREATE TABLE Snapshots (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
    Name NVARCHAR(100) NOT NULL,
    SizeGB DECIMAL(10,2) NOT NULL CHECK (SizeGB > 0),
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
CREATE INDEX IX_Snapshots_VmId_CreatedAt ON Snapshots(VmId, CreatedAt DESC);

/* Quy tắc tường lửa theo máy (mô phỏng): chỉ ghi cấu hình,
   chưa áp lên firewall thật của máy chủ. */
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

/* Cài đặt hệ thống mô phỏng (Admin/SystemSettings.aspx):
   bảo trì, % giảm giá theo kỳ, thưởng giới thiệu. */
CREATE TABLE Settings (
    [Key] NVARCHAR(100) NOT NULL PRIMARY KEY,
    [Value] NVARCHAR(500) NOT NULL
);

CREATE TABLE Transactions (
    TransactionId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL REFERENCES Users(UserId),
    Type NVARCHAR(30) NOT NULL,
    Amount DECIMAL(18,0) NOT NULL,
    Note NVARCHAR(300) NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Invoices (
    InvoiceId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL REFERENCES Users(UserId),
    VmId INT NULL REFERENCES VirtualMachines(VmId),
    Amount DECIMAL(18,0) NOT NULL,
    DiscountPercent INT NOT NULL DEFAULT 0 CHECK (DiscountPercent BETWEEN 0 AND 100),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Paid' CHECK (Status IN ('Paid','Unpaid','Refunded')),
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);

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

CREATE TABLE UsageLogs (
    UsageId INT IDENTITY(1,1) PRIMARY KEY,
    VmId INT NOT NULL REFERENCES VirtualMachines(VmId),
    CpuPercent INT NOT NULL DEFAULT 0 CHECK (CpuPercent BETWEEN 0 AND 100),
    RamPercent INT NOT NULL DEFAULT 0 CHECK (RamPercent BETWEEN 0 AND 100),
    BandwidthMb BIGINT NOT NULL DEFAULT 0,
    RecordedAt DATETIME NOT NULL DEFAULT GETDATE()
);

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

CREATE TABLE AuditLogs (
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NULL REFERENCES Users(UserId),
    Action NVARCHAR(100) NOT NULL,
    Detail NVARCHAR(500) NULL,
    IpAddress NVARCHAR(50) NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ---------- Dữ liệu mẫu ---------- */
INSERT INTO Roles(Name) VALUES ('Admin'), ('Technician'), ('Customer');

INSERT INTO Users(RoleId, FullName, Email, PasswordHash) VALUES
(1, N'Quản trị viên', 'admin@cloudcampus.local',
 '100000.ctjCVBgf6d5kXSw5qsRIlg==.AE0qGgvJoGnvpNoee4Oa50JpjfrTNNbOKQzO5qUMfZw='),
(2, N'Kỹ thuật viên', 'tech@cloudcampus.local',
 '100000.8ReVGi3I8jeAMW8EFF3a4g==.Uzhgv/Db97kXLylg12KnZuaFjDwuFeR9XUWGXcpqdUg='),
(3, N'Sinh viên mẫu', 'user@cloudcampus.local',
 '100000.ayrGz/rgPpmSNcRcQ/quAw==.s5W42g5o7Mdf0voCveG46hkK9a4qspM9fG7IceIa8wI=');

INSERT INTO Wallets(UserId, Balance)
SELECT UserId, CASE WHEN Email LIKE 'user@%' THEN 500000 ELSE 0 END FROM Users;

INSERT INTO Plans(Name, Category, CpuCores, RamGb, SsdGb, GpuCount, PricePerHour, PricePerMonth, Description) VALUES
(N'VPS Sinh viên S', 'VPS', 2, 4, 40, 0, 300, 99000, N'Làm bài tập, chạy web nhỏ, học Linux'),
(N'VPS Sinh viên M', 'VPS', 4, 8, 80, 0, 600, 189000, N'Đồ án nhóm, database, Docker cơ bản'),
(N'VPS Pro L', 'VPS', 8, 16, 160, 0, 1200, 359000, N'Chạy nhiều dịch vụ, CI/CD'),
(N'GPU Train AI T4', 'GPU', 4, 16, 100, 1, 8000, 2900000, N'Train YOLO/LLM nhỏ theo giờ, tính tiền linh hoạt'),
(N'GPU Train AI A10', 'GPU', 8, 32, 200, 1, 15000, 5400000, N'Fine-tune model lớn hơn, batch size cao'),
(N'Lưu trữ 500GB', 'Storage', 0, 0, 500, 0, 100, 49000, N'Backup dataset, ảnh, tài liệu đồ án'),
(N'Gói API AI 1M token', 'API', 0, 0, 0, 0, 0, 149000, N'API LLM cho ứng dụng sinh viên');

INSERT INTO Nodes(Name, Location, CpuTotal, RamTotalGb, SsdTotalGb, GpuTotal) VALUES
(N'Node Đồng Tháp 01', N'Phòng lab trường', 64, 256, 4000, 4),
(N'Node Cần Thơ 01', N'Trung tâm dữ liệu thuê', 128, 512, 8000, 8);

INSERT INTO Settings([Key], [Value]) VALUES
('maintenance_mode', '0'),
('maintenance_message', N'Hệ thống đang bảo trì theo kế hoạch. Máy ảo hiện tại vẫn hoạt động; vui lòng quay lại sau ít phút.'),
('term_discount_3m', '5'),
('term_discount_6m', '10'),
('term_discount_12m', '15'),
('referral_reward', '20000');

INSERT INTO Coupons(Code, DiscountPercent, PlanId, MaxUses, ExpiresAt) VALUES
('SINHVIEN20', 20, NULL, 200, DATEADD(MONTH, 3, GETDATE())),
('GPU10', 10, 4, 50, DATEADD(MONTH, 1, GETDATE()));
GO
PRINT N'CloudCampus database đã tạo xong.';
