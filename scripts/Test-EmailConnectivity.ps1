# Requires PowerShell 5.1 or later.
# Checks TCP connectivity to a mail host on common client ports
# (IMAP, IMAPS, SMTP submission, SMTPS, SMTP, POP3, POP3S).
# This does not send mail, log in, or store credentials.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$MailHost,

    [Parameter(Mandatory = $false)]
    [int[]]$Ports = @(143, 993, 587, 465, 25, 110, 995),

    [Parameter(Mandatory = $false)]
    [int]$TimeoutMs = 4000
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

$results = @()
foreach ($port in $Ports) {
    $row = [PSCustomObject]@{
        MailHost = $MailHost
        Port     = $port
        TcpOpen  = $false
        Notes    = ""
    }
    $client = $null
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($MailHost, $port, $null, $null)
        $ok = $iar.AsyncWaitHandle.WaitOne($TimeoutMs, $false)
        if ($ok -and $client.Connected) {
            $row.TcpOpen = $true
            [void]$client.EndConnect($iar)
        }
        else {
            $row.Notes = "Timed out or refused"
            try { $client.Close() } catch { }
        }
    }
    catch {
        $row.Notes = $_.Exception.Message
    }
    finally {
        if ($client) {
            $client.Close()
        }
    }
    $results += $row
}

$results | Format-Table -AutoSize
