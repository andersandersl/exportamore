param(
    [string]$HostName = "ssh.exportamore.com",
    [string]$UserName = "exportamore.com",
    [int]$Port = 22,
    [string]$RemotePath = ".",
    [string]$ProjectRoot = "C:\GitHub\exportamore"
)

$ErrorActionPreference = "Stop"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$snapshotDir = Join-Path $ProjectRoot ("_live_snapshot_" + $timestamp)
New-Item -ItemType Directory -Force $snapshotDir | Out-Null

Write-Host ("Streaming live files from {0}@{1}:{2}" -f $UserName, $HostName, $RemotePath)
Write-Host "If prompted, enter your SSH/SFTP password."

$remoteCommand = "cd '{0}' ; tar -cf - ." -f $RemotePath
ssh -p $Port ("{0}@{1}" -f $UserName, $HostName) $remoteCommand | tar -xf - -C $snapshotDir
if ($LASTEXITCODE -ne 0) {
    throw "Live stream download failed."
}

Write-Host "Snapshot saved to: $snapshotDir"
Write-Host "Next: compare/sync this snapshot into the project root."
