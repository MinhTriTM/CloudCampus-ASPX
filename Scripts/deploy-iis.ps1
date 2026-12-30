<#
.SYNOPSIS
    Script triển khai CloudCampus lên Windows Server IIS một chạm.
.DESCRIPTION
    1. Biên dịch kiểm chứng bằng aspnet_compiler.exe.
    2. Chạy Database\CloudCampus.sql (idempotent) lên SQL Server, assert đủ 16 dòng OK.
    3. Copy mã nguồn chạy trực tiếp vào thư mục IIS (mặc định C:\inetpub\CloudCampus),
       cập nhật Web.config đích theo -SqlServer/-SqlDatabase, debug=false, customErrors On.
    4. Tạo Application Pool (.NET CLR v4.0) và IIS Website, cấp quyền SQL tối thiểu
       cho AppPool identity (idempotent), kiểm tra Status.aspx HTTP 200.
    Script không chứa secret: kết nối SQL bằng Integrated Security của tài khoản
    chạy script (Administrator) và AppPool identity trên cùng máy/domain.
    Nếu SQL Server ở máy khác không cùng domain, dùng -SkipSqlAppPoolGrant và tự
    cấp quyền/đổi connection string sang SQL login riêng ở Web.config đích.
.EXAMPLE
    .\Scripts\deploy-iis.ps1 -SqlServer ".\SQLEXPRESS" -SiteName "CloudCampus" -Port 8080
#>
[CmdletBinding()]
param(
    [string]$SqlServer = ".\SQLEXPRESS",
    [string]$SqlDatabase = "CloudCampus",
    [string]$SiteName = "CloudCampus",
    [int]$Port = 8080,
    [string]$TargetPath = "C:\inetpub\CloudCampus",
    [string]$AppPoolIdentity = "",
    [switch]$SkipSqlAppPoolGrant
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
if ([string]::IsNullOrWhiteSpace($AppPoolIdentity)) {
    $AppPoolIdentity = "IIS APPPOOL\$SiteName"
}

function Assert-SqlOutput {
    param([string[]]$Output, [string]$Step)
    $text = $Output -join "`n"
    Write-Host $text
    $okCount = ([regex]::Matches($text, "(?m)\sOK\s*$")).Count
    if ($text -match "THIẾU" -or $okCount -ne 16) {
        throw "$Step thất bại: cần đủ 16 dòng OK và không có dòng THIẾU (đếm được $okCount OK)."
    }
}

Write-Host "=== [1/4] Biên dịch kiểm chứng ASP.NET Web Forms ===" -ForegroundColor Cyan
$compiler = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe"
& $compiler -v / -p $RepoRoot
if ($LASTEXITCODE -ne 0) { throw "Biên dịch thất bại (exit $LASTEXITCODE)." }

Write-Host "=== [2/4] Khởi tạo / Nâng cấp Database (Idempotent) ===" -ForegroundColor Cyan
$sqlFile = Join-Path $RepoRoot "Database\CloudCampus.sql"
$sqlOutput = sqlcmd -S $SqlServer -E -i $sqlFile -b
if ($LASTEXITCODE -ne 0) { throw "Chạy CloudCampus.sql thất bại." }
Assert-SqlOutput -Output $sqlOutput -Step "Chạy CloudCampus.sql"

Write-Host "=== [3/4] Đồng bộ mã nguồn tới $TargetPath ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
# Chỉ đồng bộ phần chạy trực tiếp; SQL/Docker/tài liệu thuộc gói nộp bài riêng.
robocopy $RepoRoot $TargetPath /MIR /XD .git .github .vs docs Database /XF *.log .env .env.example Dockerfile docker-compose.yml README.md .dockerignore .gitignore | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Robocopy thất bại (exit $LASTEXITCODE)." }
New-Item -ItemType Directory -Path (Join-Path $TargetPath "Uploads") -Force | Out-Null
icacls (Join-Path $TargetPath "Uploads") /grant "IIS_IUSRS:(OI)(CI)M" /T | Out-Null

# Cập nhật Web.config tại đích theo -SqlServer/-SqlDatabase (không sửa bản trong repo).
$targetWebConfig = Join-Path $TargetPath "Web.config"
[xml]$webConfig = Get-Content -LiteralPath $targetWebConfig -Raw
$connectionNode = $webConfig.configuration.connectionStrings.add |
    Where-Object { $_.name -eq "CloudCampusDb" } | Select-Object -First 1
if ($null -eq $connectionNode) { throw "Không tìm thấy connection string CloudCampusDb trong $targetWebConfig." }
$connectionNode.connectionString = "Data Source=$SqlServer;Initial Catalog=$SqlDatabase;Integrated Security=True;TrustServerCertificate=True"
$compilationNode = $webConfig.configuration.'system.web'.compilation
if ($null -ne $compilationNode) { $compilationNode.debug = "false" }
$customErrorsNode = $webConfig.configuration.'system.web'.customErrors
if ($null -ne $customErrorsNode) { $customErrorsNode.mode = "On" }
$webConfig.Save($targetWebConfig)
Write-Host "Đã cập nhật Web.config đích: Data Source=$SqlServer;Initial Catalog=$SqlDatabase;Integrated Security=True"

Write-Host "=== [4/4] Cấu hình IIS Website ($SiteName : $Port) ===" -ForegroundColor Cyan
Import-Module WebAdministration
if (!(Test-Path "IIS:\AppPools\$SiteName")) {
    New-WebAppPool -Name $SiteName | Out-Null
}
Set-ItemProperty "IIS:\AppPools\$SiteName" -Name managedRuntimeVersion -Value "v4.0"

if (!(Test-Path "IIS:\Sites\$SiteName")) {
    New-Website -Name $SiteName -Port $Port -PhysicalPath $TargetPath -ApplicationPool $SiteName | Out-Null
} else {
    Set-ItemProperty "IIS:\Sites\$SiteName" -Name physicalPath -Value $TargetPath
    Set-ItemProperty "IIS:\Sites\$SiteName" -Name applicationPool -Value $SiteName
}

if (-not $SkipSqlAppPoolGrant) {
    # Idempotent: tạo login/user nếu chưa có, chỉ cấp db_datareader + db_datawriter.
    $identitySql = $AppPoolIdentity.Replace("'", "''")
    $identityBracket = $AppPoolIdentity.Replace("]", "]]")
    $databaseSql = $SqlDatabase.Replace("]", "]]")
    $grantSql = @"
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'$identitySql')
    CREATE LOGIN [$identityBracket] FROM WINDOWS;
USE [$databaseSql];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'$identitySql')
    CREATE USER [$identityBracket] FOR LOGIN [$identityBracket];
IF NOT EXISTS (SELECT 1 FROM sys.database_role_members rm
               JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
               JOIN sys.database_principals m ON m.principal_id = rm.member_principal_id
               WHERE r.name = N'db_datareader' AND m.name = N'$identitySql')
    ALTER ROLE db_datareader ADD MEMBER [$identityBracket];
IF NOT EXISTS (SELECT 1 FROM sys.database_role_members rm
               JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
               JOIN sys.database_principals m ON m.principal_id = rm.member_principal_id
               WHERE r.name = N'db_datawriter' AND m.name = N'$identitySql')
    ALTER ROLE db_datawriter ADD MEMBER [$identityBracket];
"@
    sqlcmd -S $SqlServer -E -b -Q $grantSql
    if ($LASTEXITCODE -ne 0) {
        throw "Cấp quyền SQL cho AppPool identity '$AppPoolIdentity' thất bại. Nếu SQL Server khác máy/domain, chạy lại với -SkipSqlAppPoolGrant và tự cấp quyền cho tài khoản dịch vụ."
    }
    Write-Host "Đã cấp quyền db_datareader/db_datawriter cho $AppPoolIdentity trên $SqlDatabase."
}

Start-Website -Name $SiteName
$statusOk = $false
for ($attempt = 1; $attempt -le 10; $attempt++) {
    Start-Sleep -Seconds 2
    try {
        $res = Invoke-WebRequest -Uri "http://localhost:$Port/Status.aspx" -UseBasicParsing -TimeoutSec 15
        if ($res.StatusCode -eq 200) { $statusOk = $true; break }
    } catch {
        Write-Host "Chờ Status.aspx HTTP 200 (lần $attempt/10)..."
    }
}
if (-not $statusOk) { throw "Status.aspx không trả HTTP 200 tại http://localhost:$Port/Status.aspx sau deploy." }
Write-Host "Triển khai thành công! http://localhost:$Port/ (Status.aspx HTTP 200)" -ForegroundColor Green
