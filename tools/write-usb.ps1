# Erases ONE specific USB stick and writes the Ubuntu ISO to it, then reads it back.
# Find the serial and size with: Get-Disk | Where-Object BusType -eq USB | Format-List Number,FriendlyName,SerialNumber,Size
param([Parameter(Mandatory)][string]$Iso, [Parameter(Mandatory)][string]$Sha256,
  [Parameter(Mandatory)][string]$Serial, [Parameter(Mandatory)][long]$Size, [string]$TestFile)
$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'write-usb.log'
function Write-Log($m) { "$(Get-Date -Format HH:mm:ss) $m" | Out-File $log -Append -Encoding utf8; Write-Host $m }
$dev = $null; $src = $null
try {
  '' | Out-File $log -Encoding utf8
  $Iso = (Resolve-Path -LiteralPath $Iso).ProviderPath
  $want = $Sha256.ToLower()
  $m = @(Get-Disk | Where-Object { "$($_.SerialNumber)".Trim() -eq $Serial -and $_.BusType -eq 'USB' -and
      $_.Size -eq $Size -and -not $_.IsBoot -and -not $_.IsSystem })
  if ($m.Count -ne 1) { throw "Expected exactly one matching USB stick, found $($m.Count). Nothing was changed." }
  $n = $m[0].Number
  $len = (Get-Item $iso).Length
  if ($len -lt 1GB -or $len % 512) { throw 'The ISO has an unexpected size. Nothing was changed.' }

  Add-Type -TypeDefinition @'
using System; using System.IO; using System.Runtime.InteropServices; using Microsoft.Win32.SafeHandles;
public static class RawDisk {
  [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)]
  static extern SafeFileHandle CreateFile(string n, uint a, uint s, IntPtr p, uint c, uint f, IntPtr t);
  public static FileStream Open(int number) {
    var h = CreateFile(@"\\.\PhysicalDrive" + number, 0xC0000000, 3, IntPtr.Zero, 3, 0x80000000, IntPtr.Zero);
    if (h.IsInvalid) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
    return new FileStream(h, FileAccess.ReadWrite, 4194304);
  }
  public static int Fill(Stream s, byte[] b, int want) {
    int got = 0; while (got < want) { int r = s.Read(b, got, want - got); if (r == 0) break; got += r; } return got;
  }
}
'@
  if (-not $TestFile) {
    # Only continue if the stick still holds the Ubuntu copy written earlier.
    $t = New-Object byte[] 65536; $dev = [RawDisk]::Open($n); [void][RawDisk]::Fill($dev, $t, 65536); $dev.Dispose(); $dev = $null
    if ([Text.Encoding]::ASCII.GetString($t, 32808, 9) -ne 'T2-UBUNTU') { throw 'The stick does not hold the earlier Ubuntu copy. Nothing was changed.' }
    try { Clear-Disk -Number $n -RemoveData -RemoveOEM -Confirm:$false } catch { Write-Log "Clear-Disk: $($_.Exception.Message)" }
    Start-Sleep 2
  }
  if ($TestFile) { $dev = New-Object IO.FileStream $TestFile, 'Create', 'ReadWrite' } else { $dev = [RawDisk]::Open($n) }
  Write-Log "Writing to $(if ($TestFile) { $TestFile } else { "disk $n" })"
  $src = [IO.File]::OpenRead($iso)
  $bs = 4194304
  $first = New-Object byte[] $bs; $buf = New-Object byte[] $bs

  # The first block holds the partition table; writing it last keeps Windows from mounting a half-written stick.
  $sha = [Security.Cryptography.SHA256]::Create()
  if ([RawDisk]::Fill($src, $first, $bs) -ne $bs) { throw 'Short read from the ISO.' }
  [void]$sha.TransformBlock($first, 0, $bs, $null, 0)
  [void]$dev.Seek($bs, 'Begin'); $pos = [long]$bs; $next = 0
  while ($pos -lt $len) {
    $k = [int][Math]::Min([long]$bs, [long]($len - $pos))
    if ([RawDisk]::Fill($src, $buf, $k) -ne $k) { throw 'Short read from the ISO.' }
    [void]$sha.TransformBlock($buf, 0, $k, $null, 0)
    $dev.Write($buf, 0, $k); $pos += $k
    $pc = [int][Math]::Floor(100 * $pos / $len); if ($pc -ge $next) { Write-Log "Writing $pc%"; $next = $pc + 10 }
  }
  [void]$sha.TransformFinalBlock($buf, 0, 0)
  $h = [BitConverter]::ToString($sha.Hash).Replace('-', '').ToLower()
  if ($h -ne $want) { throw "The ISO's checksum is wrong ($h)." }
  $dev.Flush()
  [void]$dev.Seek(0, 'Begin'); $dev.Write($first, 0, $bs); $dev.Flush($true)

  Write-Log 'Reading the stick back'
  $sha = [Security.Cryptography.SHA256]::Create()
  [void]$dev.Seek(0, 'Begin'); $pos = [long]0; $next = 0
  while ($pos -lt $len) {
    $k = [int][Math]::Min([long]$bs, [long]($len - $pos))
    if ([RawDisk]::Fill($dev, $buf, $k) -ne $k) { throw 'Short read from the stick.' }
    [void]$sha.TransformBlock($buf, 0, $k, $null, 0); $pos += $k
    $pc = [int][Math]::Floor(100 * $pos / $len); if ($pc -ge $next) { Write-Log "Checking $pc%"; $next = $pc + 10 }
  }
  [void]$sha.TransformFinalBlock($buf, 0, 0)
  $h = [BitConverter]::ToString($sha.Hash).Replace('-', '').ToLower()
  Write-Log "Stick checksum $h"
  if ($h -ne $want) { throw 'The stick does not match the ISO.' }
  $dev.Dispose(); $dev = $null
  if (-not $TestFile) { Update-Disk -Number $n -ErrorAction SilentlyContinue }
  Write-Log 'RESULT OK'
  Write-Host 'The USB stick is ready. You can close this window.' -ForegroundColor Green
} catch { Write-Log "RESULT FAILED: $($_.Exception.Message)"; exit 1 }
finally { if ($dev) { try { $dev.Dispose() } catch {} }; if ($src) { $src.Dispose() } }
