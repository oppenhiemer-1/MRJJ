<#
  Builds the release app and packs dist/MRJ-Admin.msix and a portable dist/MRJ-Admin-windows.zip,
  optionally code-signing everything.

  Unsigned (Developer Mode installs only):
    powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com

  Signed with a certificate installed in your Windows certificate store (no password needed):
    powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com -Thumbprint <SHA1>

  Signed with a .pfx file (you are prompted for its password):
    powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com -PfxPath C:\certs\mrj.pfx

  When signing, every unsigned .exe/.dll in the release folder is signed (so Smart App Control accepts the app),
  the package Publisher is set to the certificate's subject, and the .msix is signed.
  The msix package generates the manifest, images and resources.pri; packing uses the Windows SDK makeappx
  (the copy bundled with the msix package fails to start on some machines).
#>
param(
  [string]$ApiBase = 'http://localhost:8080',
  [string]$Thumbprint,
  [string]$PfxPath,
  [string]$TimestampUrl = 'http://timestamp.digicert.com',
  [switch]$SkipBuild
)
$ErrorActionPreference = 'Stop'
$app = Split-Path $PSScriptRoot -Parent
$release = Join-Path $app 'build\windows\x64\runner\Release'
$msix = Join-Path (Split-Path $app -Parent) 'dist\MRJ-Admin.msix'

$sdk = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64" -Directory |
  Where-Object { Test-Path (Join-Path $_.FullName 'makeappx.exe') } | Sort-Object Name -Descending | Select-Object -First 1
if (-not $sdk) { throw 'Windows SDK not found (makeappx.exe / signtool.exe); install the Windows 11 SDK' }
$makeappx = Join-Path $sdk.FullName 'makeappx.exe'
$signtool = Join-Path $sdk.FullName 'signtool.exe'

# Resolve the signing certificate, if any.
$cert = $null; $signArgs = $null
if ($Thumbprint) {
  $tp = $Thumbprint -replace '\s', ''
  $cert = Get-ChildItem Cert:\CurrentUser\My, Cert:\LocalMachine\My | Where-Object Thumbprint -eq $tp | Select-Object -First 1
  if (-not $cert) { throw "No certificate with thumbprint $tp in CurrentUser\My or LocalMachine\My" }
  $signArgs = @('/sha1', $tp)
} elseif ($PfxPath) {
  $secure = Read-Host "Password for $(Split-Path $PfxPath -Leaf)" -AsSecureString
  $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
  $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($PfxPath, $plain)
  $signArgs = @('/f', $PfxPath, '/p', $plain)
}
if ($cert -and -not $cert.HasPrivateKey) { throw "Certificate $($cert.Subject) has no private key" }

function Invoke-Sign([string[]]$files) {
  & $signtool sign /fd SHA256 /tr $TimestampUrl /td SHA256 @signArgs @files
  if ($LASTEXITCODE -ne 0) { throw 'signtool failed' }
}

Push-Location $app
try {
  if (-not $SkipBuild) {
    flutter build windows --release --dart-define=API_BASE=$ApiBase
    if ($LASTEXITCODE -ne 0) { throw 'flutter build failed' }
  }

  # Writes AppxManifest.xml, Images and resources.pri into the release folder; its own packing step may fail.
  dart run msix:create --build-windows false
  $manifest = Join-Path $release 'AppxManifest.xml'
  if (-not (Test-Path $manifest)) { throw 'AppxManifest.xml was not generated' }

  if ($cert) {
    $unsigned = Get-ChildItem $release -Recurse -Include *.exe, *.dll |
      Where-Object { (Get-AuthenticodeSignature $_.FullName).Status -ne 'Valid' } | ForEach-Object FullName
    if ($unsigned) { "Signing $($unsigned.Count) binaries"; Invoke-Sign $unsigned }
    # The package Publisher must equal the certificate subject or the signed package won't install.
    $xml = [IO.File]::ReadAllText($manifest)
    $xml = [regex]::Replace($xml, 'Publisher="[^"]*"', ('Publisher="' + [Security.SecurityElement]::Escape($cert.Subject) + '"'), 1)
    [IO.File]::WriteAllText($manifest, $xml)
  }

  New-Item -ItemType Directory -Force (Split-Path $msix) | Out-Null
  & $makeappx pack /o /d $release /p $msix
  if ($LASTEXITCODE -ne 0) { throw 'makeappx failed' }
  if ($cert) { Invoke-Sign @($msix) }

  # Portable copy (plan 14 fallback): unzip anywhere and run mrj.exe, no Developer Mode or install needed.
  # The Visual C++ runtime goes next to the exe because a clean Windows may not have it.
  $zip = Join-Path (Split-Path $msix) 'MRJ-Admin-windows.zip'
  $stage = Join-Path ([IO.Path]::GetTempPath()) 'MRJ-Admin'
  if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
  Copy-Item $release $stage -Recurse
  foreach ($msixOnly in 'AppxManifest.xml', 'Images', 'resources.pri') { Remove-Item -Recurse -Force (Join-Path $stage $msixOnly) -ErrorAction SilentlyContinue }
  foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    Copy-Item (Join-Path $env:SystemRoot "System32\$dll") $stage
  }
  if (Test-Path $zip) { Remove-Item $zip }
  Compress-Archive -Path $stage -DestinationPath $zip
  Remove-Item -Recurse -Force $stage

  Get-Item $msix, $zip | Select-Object FullName, Length
  if ($cert) { Get-AuthenticodeSignature (Join-Path $release 'mrj.exe'), $msix | Select-Object Path, Status }
} finally { Pop-Location }
