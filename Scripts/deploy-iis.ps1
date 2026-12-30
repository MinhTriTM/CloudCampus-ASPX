<#
.SYNOPSIS
    Script triển khai CloudCampus lên Windows Server IIS một chạm.
.DESCRIPTION
    1. Chạy Database\CloudCampus.sql (idempotent) lên SQL Server.
    2. Biên dịch kiểm chứng bằng aspnet_compiler.exe.
    3. Copy mã nguồn vào thư mục IIS (mặc định C:\inetpub\CloudCampus).
    4. Tạo Application Pool (.NET CLR v4.0) và IIS Website, kiểm tra HTTP 200.
.EXAMPLE
    .\Scripts\deploy-iis.ps1 -SqlServer ".\SQLEXPRESS" -SiteName "CloudCampus" -Port 8080
#>
[CmdletBinding()]
param(
    [string]$SqlServer = ".\SQLEXPRESS",
    [string]$SiteName = "CloudCampus",
    [int]$Port = 8080,
    [string]$TargetPath = "C:\inetpub\CloudCampus"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")

Write-Host "=== [1/4] Biên dịch kiểm chứng ASP.NET Web Forms ===" -ForegroundColor Cyan
$compiler = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe"
& $compiler -v / -p $RepoRoot
if ($LASTEXITCODE -ne 0) { throw "Biên dịch thất bại (exit $LASTEXITCODE)." }

Write-Host "=== [2/4] Khởi tạo / Nâng cấp Database (Idempotent) ===" -ForegroundColor Cyan
$sqlFile = Join-Path $RepoRoot "Database\CloudCampus.sql"
sqlcmd -S $SqlServer -E -i $sqlFile -b
if ($LASTEXITCODE -ne 0) { throw "Chạy CloudCampus.sql thất bại." }

Write-Host "=== [3/4] Đồng bộ mã nguồn tới $TargetPath ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
robocopy $RepoRoot $TargetPath /MIR /XD .git .github .vs docs /XF *.log .env | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Robocopy thất bại (exit $LASTEXITCODE)." }
$webConfig = Join-Path $TargetPath "Web.config"
if (Test-Path $webConfig) {
    [xml]$configXml = Get-Content $webConfig
    $node = $configXml.configuration.connectionStrings.add | Where-Object { $_.name -eq "CloudCampusDb" }
    if ($node) {
        $node.connectionString = "Data Source=$SqlServer;Initial Catalog=CloudCampus;Integrated Security=True;TrustServerCertificate=True"
        $configXml.Save($webConfig)
        Write-Host "Da dong bo connectionString CloudCampusDb theo -SqlServer $SqlServer"
    }
}
Write-Warning "AppPool identity phai co quyen vao DB CloudCampus neu dung Integrated Security; cap quyen cho IIS AppPool\$SiteName trong SQL Server truoc khi demo."
New-Item -ItemType Directory -Path (Join-Path $TargetPath "Uploads") -Force | Out-Null
icacls (Join-Path $TargetPath "Uploads") /grant "IIS_IUSRS:(OI)(CI)M" /T | Out-Null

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

Start-Website -Name $SiteName
Start-Sleep -Seconds 2
$res = Invoke-WebRequest -Uri "http://localhost:$Port/Status.aspx" -UseBasicParsing -TimeoutSec 15
Write-Host "Triển khai thành công! http://localhost:$Port/ (HTTP $($res.StatusCode))" -ForegroundColor Green
