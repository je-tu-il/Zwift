<#
  Configure Zwift pour le serveur local, ou annule tout.
    activer     hosts + certificat + cacert.pem        (administrateur)
    desactiver  remet Zwift en mode normal en ligne    (administrateur)
    jouer       démarre le serveur, puis le jeu, puis arrête le serveur
    etat        affiche ce qui est en place
  -HostsPath, -ZwiftDir et -SansMagasin servent aux tests.
#>
param(
  [ValidateSet('activer', 'desactiver', 'jouer', 'etat')][string]$Action = 'etat',
  [string]$HostsPath = "$env:WINDIR\System32\drivers\etc\hosts",
  [string]$ZwiftDir,
  [string]$ServeurDir = "$env:ProgramData\ZwiftOffline",
  [switch]$SansMagasin,
  [switch]$Silencieux
)
$ErrorActionPreference = 'Stop'
$Marque = '# zoffline'
$Domaines = 'us-or-rly101.zwift.com secure.zwift.com cdn.zwift.com launcher.zwift.com'
$PemPath = Join-Path $PSScriptRoot 'zoffline-cert.pem'
$Latin1 = [Text.Encoding]::GetEncoding(28591)   # aller-retour sans perte, quel que soit l'encodage

function Find-Zwift {
  if ($ZwiftDir) { return $ZwiftDir }
  $places = @()
  foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*') {
    $places += Get-ItemProperty $k -ErrorAction SilentlyContinue |
      Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -like 'Zwift*' -and $_.DisplayName -notlike '*Offline*' -and $_.PSObject.Properties['InstallLocation'] } |
      ForEach-Object { $_.InstallLocation }
  }
  $places += "${env:ProgramFiles(x86)}\Zwift", "$env:ProgramFiles\Zwift"
  $places | Where-Object { $_ -and (Test-Path (Join-Path $_ 'ZwiftApp.exe')) } | Select-Object -First 1
}

function Get-Cert {
  $c = New-Object Security.Cryptography.X509Certificates.X509Certificate2
  $c.Import($Latin1.GetBytes([IO.File]::ReadAllText($PemPath, $Latin1)))
  $c
}

function Use-RootStore([scriptblock]$Do) {
  $s = New-Object Security.Cryptography.X509Certificates.X509Store('Root', 'LocalMachine')
  $s.Open('ReadWrite')
  try { & $Do $s } finally { $s.Close() }
}

function Get-HostsWithoutUs([string]$text) {
  # Ne retire que des redirections locales de Zwift, jamais les autres lignes.
  $keep = $text -split "`r?`n" | Where-Object { $_ -notmatch '^\s*(127\.0\.0\.1|::1)\s.*\.zwift\.com' }
  ($keep -join "`r`n").TrimEnd()
}

function Set-Hosts([bool]$On) {
  $old = if (Test-Path $HostsPath) { [IO.File]::ReadAllText($HostsPath, $Latin1) } else { '' }
  $new = Get-HostsWithoutUs $old
  if ($On) { $new += "`r`n127.0.0.1 $Domaines $Marque" }
  $new = $new.TrimStart("`r", "`n") + "`r`n"
  if ($new -eq $old) { return }
  $bak = "$HostsPath.avant-zoffline"
  if ($On -and -not (Test-Path $bak)) { [IO.File]::WriteAllText($bak, $old, $Latin1) }
  [IO.File]::WriteAllText($HostsPath, $new, $Latin1)
}

function Set-Cacert([string]$dir, [bool]$On) {
  $f = Join-Path $dir 'data\cacert.pem'
  if (-not (Test-Path $f)) { return $false }
  $pem = ([IO.File]::ReadAllText($PemPath, $Latin1) -replace "`r", '').Trim()
  $txt = [IO.File]::ReadAllText($f, $Latin1) -replace "`r", ''
  $has = $txt.Contains($pem)
  if ($On -and -not $has) { [IO.File]::WriteAllText($f, $txt.TrimEnd() + "`n" + $pem + "`n", $Latin1) }
  if (-not $On -and $has) { [IO.File]::WriteAllText($f, $txt.Replace($pem, '').TrimEnd() + "`n", $Latin1) }
  $true
}

function Show([string]$text) {
  Write-Host $text
  if (-not $Silencieux) {
    Add-Type -AssemblyName System.Windows.Forms
    [void][Windows.Forms.MessageBox]::Show($text, 'Zwift Offline')
  }
}

function Test-Port([int]$p) {
  $c = New-Object Net.Sockets.TcpClient
  try { $c.Connect('127.0.0.1', $p); $true } catch { $false } finally { $c.Dispose() }
}

$dir = Find-Zwift
switch ($Action) {
  'activer' {
    Set-Hosts $true
    if (-not $SansMagasin) { $cert = Get-Cert; Use-RootStore { param($s) $s.Add($cert) } }
    if ($dir) {
      if (Set-Cacert $dir $true) { Write-Host 'Mode hors-ligne actif.' }
      else { Show "Zwift n'a pas encore téléchargé ses données. Lancez-le une fois en ligne, puis relancez « Activer le mode hors-ligne »." }
    } else { Show "Zwift n'est pas installé. Installez-le, puis relancez « Activer le mode hors-ligne »." }
  }
  'desactiver' {
    Set-Hosts $false
    if (-not $SansMagasin) { $cert = Get-Cert; Use-RootStore { param($s) $s.Remove($cert) } }
    if ($dir) { [void](Set-Cacert $dir $false) }
    Write-Host 'Zwift est revenu en mode en ligne.'
  }
  'etat' {
    $h = [IO.File]::ReadAllText($HostsPath, $Latin1)
    "Zwift      : $(if ($dir) { $dir } else { 'non trouvé' })"
    "Hosts      : $(if ($h -match '(?m)^\s*127\.0\.0\.1\s.*secure\.zwift\.com') { 'hors-ligne' } else { 'en ligne' })"
    $v = if ($dir) { Get-ChildItem $dir -Filter 'Zwift_ver_cur*.xml' -ErrorAction SilentlyContinue | Select-Object -First 1 }
    if ($v) { "Version    : $(([xml](Get-Content $v.FullName -Raw)).Zwift.version)" }
    "Serveur    : $(if (Test-Port 443) { 'port 443 ouvert' } else { 'arrêté' })"
  }
  'jouer' {
    if (-not $dir) { Show "Zwift n'est pas installé sur ce PC."; exit 1 }
    $h = [IO.File]::ReadAllText($HostsPath, $Latin1)
    if ($h -notmatch '(?m)^\s*127\.0\.0\.1\s.*secure\.zwift\.com') { Show 'Lancez d''abord « Activer le mode hors-ligne ».'; exit 1 }
    if (Test-Port 443) { Show 'Le port 443 est déjà utilisé par un autre programme. Fermez-le, puis réessayez.'; exit 1 }
    $exe = Get-ChildItem $ServeurDir -Filter 'zoffline*.exe' | Select-Object -First 1
    $env:ZOFFLINE_SERVER_HOST = '127.0.0.1'      # rien n'est exposé au réseau
    $srv = Start-Process $exe.FullName -WorkingDirectory $ServeurDir -WindowStyle Minimized -PassThru
    try {
      $limit = (Get-Date).AddSeconds(90)
      while (-not (Test-Port 443)) {
        if ($srv.HasExited -or (Get-Date) -gt $limit) { Show 'Le serveur local n''a pas démarré.'; exit 1 }
        Start-Sleep -Milliseconds 500
      }
      Start-Process (Join-Path $dir 'ZwiftApp.exe') -WorkingDirectory $dir -Wait
    } finally {
      # l'exécutable PyInstaller lance un processus enfant : arrêter les deux
      Get-CimInstance Win32_Process -Filter "ParentProcessId=$($srv.Id)" | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
      Stop-Process -Id $srv.Id -Force -ErrorAction SilentlyContinue
    }
  }
}
