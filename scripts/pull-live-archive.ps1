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
$localArchive = Join-Path $snapshotDir "live-site.tar.gz"
$remoteArchive = "/tmp/live-site-$timestamp.tar.gz"

New-Item -ItemType Directory -Force $snapshotDir | Out-Null

Write-Host ("Creating remote archive at {0}@{1}:{2}" -f $UserName, $HostName, $RemotePath)
Write-Host "If prompted, enter your SSH/SFTP password."
ssh -p $Port ("{0}@{1}" -f $UserName, $HostName) ("cd '{0}' ; tar --warning=no-file-changed -czf '{1}' --exclude='./live-site-*.tar.gz' . ; rc=`$? ; if [ `$rc -gt 1 ]; then exit `$rc; fi ; test -s '{1}'" -f $RemotePath, $remoteArchive)
if ($LASTEXITCODE -ne 0) {
    throw "Remote archive creation failed."
}

Write-Host "Downloading archive to local snapshot directory"
scp -P $Port ("{0}@{1}:{2}" -f $UserName, $HostName, $remoteArchive) $localArchive
if ($LASTEXITCODE -ne 0) {
    if (-not (Test-Path $localArchive) -or ((Get-Item $localArchive).Length -le 0)) {
        throw "Archive download failed."
    }
    Write-Host "scp returned non-zero, but archive exists locally; continuing."
}

Write-Host "Extracting archive locally"
tar -xzf $localArchive -C $snapshotDir
if ($LASTEXITCODE -ne 0) {
    throw "Local archive extraction failed."
}

Write-Host "Cleaning up remote archive"
ssh -p $Port ("{0}@{1}" -f $UserName, $HostName) ("cd '{0}' ; rm -f '{1}'" -f $RemotePath, $remoteArchive)

Remove-Item -Force $localArchive
Write-Host "Snapshot saved to: $snapshotDir"
Write-Host "Next: sync snapshot files into project root if needed."
