param(
    [string]$HostName = "ssh.exportamore.com",
    [string]$UserName = "exportamore.com",
    [int]$Port = 22
)

$ErrorActionPreference = "Stop"

Write-Host "Connecting to $UserName@$HostName on port $Port"
Write-Host "If prompted, enter your hosting SSH/SFTP password."
ssh -p $Port ("{0}@{1}" -f $UserName, $HostName)
if ($LASTEXITCODE -ne 0) {
    throw "SSH session ended with exit code $LASTEXITCODE."
}
