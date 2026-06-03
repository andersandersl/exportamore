param(
    [string]$HostName = "ssh.exportamore.com",
    [string]$UserName = "exportamore.com",
    [int]$Port = 22,
    [string]$RemotePath = "public_html",
    [string]$ProjectRoot = "C:\GitHub\exportamore"
)

$ErrorActionPreference = "Stop"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$snapshotDir = Join-Path $ProjectRoot ("_live_snapshot_" + $timestamp)
New-Item -ItemType Directory -Force $snapshotDir | Out-Null

Write-Host ("Downloading live files from {0}@{1}:{2}" -f $UserName, $HostName, $RemotePath)
scp -P $Port -r ("{0}@{1}:{2}/*" -f $UserName, $HostName, $RemotePath) $snapshotDir
if ($LASTEXITCODE -ne 0) {
    throw "File download failed."
}

Write-Host "Snapshot saved to: $snapshotDir"
Write-Host "Next: inspect snapshot, then sync selected files into project root."
