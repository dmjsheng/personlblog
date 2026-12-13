# Deploy the static blog to Aliyun /srv/blog
#
# Usage:
#   $env:BLOG_HOST = "x.x.x.x"
#   .\deploy.ps1
#   .\deploy.ps1 -HostAddr 1.2.3.4
#
# NOTE: keep this file ASCII-only. PowerShell here reads .ps1 with the legacy
# code page, so non-ASCII text breaks parsing unless the file has a BOM.

param(
  [string]$Key = "$env:USERPROFILE\.ssh\dingding6_deploy",
  [string]$HostAddr = $env:BLOG_HOST,
  [string]$RemoteDir = "/srv/blog",
  [string]$Source = "site",
  [switch]$SkipBackup
)

$ErrorActionPreference = "Stop"

if (-not $HostAddr) { throw "Missing server address: set `$env:BLOG_HOST or pass -HostAddr." }
if (-not (Test-Path $Key)) { throw "SSH key not found: $Key" }
if (-not (Test-Path $Source)) { throw "Source folder not found: $Source" }

# README.md is local-only. Everything else gets synced, so new files need no script change.
$items = Get-ChildItem -LiteralPath $Source -Force |
  Where-Object { $_.Name -ne "README.md" } |
  ForEach-Object { $_.Name }

$archive = "blog-deploy.tar.gz"
Remove-Item -LiteralPath $archive -ErrorAction SilentlyContinue
tar -czf $archive -C $Source @items
Write-Host ("packed: {0} bytes" -f (Get-Item $archive).Length)

scp -i $Key -o BatchMode=yes $archive "root@$HostAddr`:/tmp/blog-deploy.tar.gz"
Write-Host "uploaded"

$skip = if ($SkipBackup) { "1" } else { "0" }
$script = @"
set -e
if [ "$skip" != "1" ]; then
  STAMP=`$(date +%Y%m%d-%H%M%S)
  cp -a $RemoteDir $RemoteDir.bak.`$STAMP
  echo "backup: $RemoteDir.bak.`$STAMP"
  ls -dt $RemoteDir.bak.* 2>/dev/null | tail -n +6 | xargs -r rm -rf
fi
find $RemoteDir -mindepth 1 -maxdepth 1 -exec rm -rf {} +
tar -xzf /tmp/blog-deploy.tar.gz -C $RemoteDir
find $RemoteDir -type d -exec chmod 755 {} \;
find $RemoteDir -type f -exec chmod 644 {} \;
echo "extracted: `$(find $RemoteDir -type f | wc -l) files"
"@
$script = $script -replace "`r`n", "`n"
$script | ssh -i $Key -o BatchMode=yes "root@$HostAddr" "bash -s"

Write-Host "`n--- live check ---"
foreach ($u in @("/", "/notes.html", "/notes/a158-drl-flash.html", "/resume.html", "/styles.css", "/main.js")) {
  $code = & curl.exe -sS -o NUL -w "%{http_code}" "https://www.dingding6.xyz$u" 2>$null
  "{0,-32} {1}" -f $u, $code
}
