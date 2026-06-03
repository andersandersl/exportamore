param(
    [string]$HostName = "ssh.exportamore.com",
    [string]$UserName = "exportamore.com",
    [int]$Port = 22,
    [string]$RemotePath = "public_html",
    [string]$ProjectRoot = "C:\GitHub\exportamore"
)

$ErrorActionPreference = "Stop"

Write-Host ("Uploading local files to {0}@{1}:{2}" -f $UserName, $HostName, $RemotePath)
Write-Host "Warning: this command copies your local project into live target path."
scp -P $Port -r ("$ProjectRoot\*") ("{0}@{1}:{2}" -f $UserName, $HostName, $RemotePath)
if ($LASTEXITCODE -ne 0) {
    throw "Upload failed."
}

Write-Host "Upload complete."
