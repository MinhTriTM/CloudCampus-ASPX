# Tạo hash PBKDF2 đúng định dạng PasswordHasher.cs: iterations.salt.hash
# Dùng khi cần đổi mật khẩu tài khoản mẫu trong database.
# Ví dụ: .\TaoHashMatKhau.ps1 -Password "MatKhauMoi@123"
param([Parameter(Mandatory=$true)][string]$Password)

$iterations = 100000
$salt = New-Object byte[] 16
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($salt)
$pbkdf2 = New-Object System.Security.Cryptography.Rfc2898DeriveBytes(
    $Password, $salt, $iterations,
    [System.Security.Cryptography.HashAlgorithmName]::SHA256)
$hash = $pbkdf2.GetBytes(32)
Write-Output ("{0}.{1}.{2}" -f $iterations,
    [Convert]::ToBase64String($salt), [Convert]::ToBase64String($hash))
