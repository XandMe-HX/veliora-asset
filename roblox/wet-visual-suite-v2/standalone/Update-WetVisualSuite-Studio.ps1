# Wet Visual Suite native Studio download updater (Windows PowerShell 5.1+).
# Downloads an inert, disabled LocalScript model. Does not execute downloaded code.
param(
    [string]$Destination = (Join-Path $HOME 'Downloads\WetVisualSuite')
)
$ErrorActionPreference = 'Stop'
$base = 'https://raw.githubusercontent.com/XandMe-HX/veliora-asset/development/wet-visual-suite-v2.0/roblox/wet-visual-suite-v2/standalone/'
$name = 'WetVisualSuite-v2.0-standalone-alpha.1.rbxmx'
$manifest = Invoke-RestMethod -Uri ($base + 'ALPHA_MANIFEST.json')
$entries = @($manifest.files | Where-Object { $_.path -ceq $name })
if ($entries.Count -ne 1 -or $entries[0].gitBlob -notmatch '^[0-9a-f]{40}$') {
    throw 'Unexpected manifest. No file was replaced.'
}
$expected = $entries[0].gitBlob
$null = New-Item -ItemType Directory -Path $Destination -Force
$target = Join-Path $Destination $name
$temp = Join-Path $Destination ([Guid]::NewGuid().ToString() + '.tmp')
try {
    Invoke-WebRequest -UseBasicParsing -Uri ($base + $name) -OutFile $temp
    $bytes = [IO.File]::ReadAllBytes($temp)
    $header = [Text.Encoding]::ASCII.GetBytes('blob ' + $bytes.Length + [char]0)
    $sha = [Security.Cryptography.SHA1]::Create()
    try {
        $null = $sha.TransformBlock($header, 0, $header.Length, $header, 0)
        $null = $sha.TransformFinalBlock($bytes, 0, $bytes.Length)
        $actual = [BitConverter]::ToString($sha.Hash).Replace('-', '').ToLowerInvariant()
    } finally { $sha.Dispose() }
    if ($actual -cne $expected) {
        throw 'Git blob mismatch. Branch may have changed during download. No file was replaced.'
    }
    # Preserve prior model when replacing. Never alter an open Studio project.
    if (Test-Path -LiteralPath $target) {
        $backup = $target + '.' + [Guid]::NewGuid().ToString() + '.bak'
        [IO.File]::Replace($temp, $target, $backup)
        Write-Host "Previous file: $backup"
    } else {
        [IO.File]::Move($temp, $target)
    }
    Write-Host "Downloaded: $target"
    Write-Host "Manifest version: $($manifest.version)"
    Write-Host "Git blob: $actual"
    Write-Host 'Inspect and import the model in your own Roblox Studio test place. Runtime not verified.'
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
