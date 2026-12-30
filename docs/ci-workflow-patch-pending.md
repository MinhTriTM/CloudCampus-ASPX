# Patch CI chờ áp thủ công — `.github/workflows/ci-cd.yml`

GitHub App của Muse bị chặn ghi `.github/workflows/*` (403 Resource not
accessible by integration khi push nhánh `fix/production-deploy-ci-zip`,
31/12/2026), nên hai thay đổi CI dưới đây **chưa nằm trong workflow**.
Leader/owner áp thủ công qua giao diện web GitHub (hoặc máy local có quyền
workflow), kiểm tra CI xanh, rồi xóa file này. Nội dung đã kiểm tra tĩnh
(YAML hợp lệ) trên Linux; chưa chạy CI Windows thật.

Thay hai step `Verify SQL Script Idempotency` và `Package Release Artifact`
+ `Upload Release Artifact` hiện tại bằng:

```yaml
      - name: Verify SQL Script Idempotency (2 runs on LocalDB)
        shell: pwsh
        run: |
          sqllocaldb start MSSQLLocalDB
          function Invoke-SqlAndAssert {
            param([string]$Step)
            Write-Host "=== $Step ==="
            $output = sqlcmd -S "(localdb)\MSSQLLocalDB" -E -i "Database\CloudCampus.sql" -b
            $exitCode = $LASTEXITCODE
            $text = $output -join "`n"
            Write-Host $text
            if ($exitCode -ne 0) { exit $exitCode }
            $okCount = ([regex]::Matches($text, "(?m)\sOK\s*$")).Count
            if ($text -match "THIẾU" -or $okCount -ne 16) {
              Write-Error "$Step thất bại: cần đủ 16 dòng OK và không có dòng THIẾU (đếm được $okCount OK)."
              exit 1
            }
            Write-Host "$Step PASSED (16/16 bảng OK)."
          }
          Invoke-SqlAndAssert "Lần chạy 1: Tạo DB + 16 bảng + dữ liệu mẫu"
          Invoke-SqlAndAssert "Lần chạy 2: Kiểm chứng Idempotent"

      - name: Package Release Artifact
        shell: pwsh
        run: |
          # Zip deploy trực tiếp: chỉ phần chạy được trên IIS/Azure.
          $staging = Join-Path $env:RUNNER_TEMP "CloudCampus-Release"
          New-Item -ItemType Directory -Path $staging -Force | Out-Null
          $exclude = @(".git", ".github", ".vs", "docs", "Uploads", "Database",
                       "Dockerfile", "docker-compose.yml", "README.md",
                       ".env", ".env.example", ".dockerignore", ".gitignore")
          Get-ChildItem -Path $PWD -Force | Where-Object { $exclude -notcontains $_.Name } | Copy-Item -Destination $staging -Recurse -Force
          New-Item -ItemType Directory -Path (Join-Path $staging "Uploads") -Force | Out-Null
          Compress-Archive -Path "$staging\*" -DestinationPath "$PWD\CloudCampus-release.zip" -Force
          Write-Host "Đã đóng gói CloudCampus-release.zip (deploy trực tiếp)"

          # Zip nộp bài riêng: source + SQL + báo cáo/slide trong docs/.
          $submission = Join-Path $env:RUNNER_TEMP "CloudCampus-Submission"
          New-Item -ItemType Directory -Path $submission -Force | Out-Null
          $submissionExclude = @(".git", ".github", ".vs", "Uploads", ".env")
          Get-ChildItem -Path $PWD -Force | Where-Object { $submissionExclude -notcontains $_.Name } | Copy-Item -Destination $submission -Recurse -Force
          New-Item -ItemType Directory -Path (Join-Path $submission "Uploads") -Force | Out-Null
          Compress-Archive -Path "$submission\*" -DestinationPath "$PWD\CloudCampus-submission.zip" -Force
          Write-Host "Đã đóng gói CloudCampus-submission.zip (nộp bài: SQL + báo cáo/slide)"

      - name: Upload Release Artifact
        uses: actions/upload-artifact@v4
        with:
          name: CloudCampus-release
          path: |
            CloudCampus-release.zip
            CloudCampus-submission.zip
          retention-days: 14

```

Kết quả mong đợi:

- Sau mỗi lần chạy `Database/CloudCampus.sql`, CI đếm dòng `OK`, yêu cầu
  đúng 16 và không có `THIẾU`; thiếu thì fail kèm output SQL (issue #10).
- `CloudCampus-release.zip` chỉ chứa phần deploy trực tiếp, loại
  `Database/`, `Dockerfile`, `docker-compose.yml`, `README.md`,
  `.env.example`, `docs/`; `CloudCampus-submission.zip` là bản nộp bài
  riêng gồm SQL + báo cáo/slide (issue #12).
