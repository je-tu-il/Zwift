# Essaie la configuration sur des fichiers temporaires : ne touche ni au vrai hosts ni aux certificats.
$ErrorActionPreference = 'Stop'
$t = Join-Path ([IO.Path]::GetTempPath()) ("zoff" + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory "$t\Zwift\data")
$s = Join-Path $PSScriptRoot '..\zoffline.ps1'
$hosts = "# caf" + [char]0xE9 + "`r`n127.0.0.1 localhost`r`n10.0.0.5 nas.zwift-club.local`r`n"
$l1 = [Text.Encoding]::GetEncoding(28591)
[IO.File]::WriteAllText("$t\hosts", $hosts, $l1)
[IO.File]::WriteAllText("$t\Zwift\data\cacert.pem", "AUTRE CERT`n", $l1)
[IO.File]::WriteAllText("$t\Zwift\ZwiftApp.exe", '')
$p = @{ HostsPath = "$t\hosts"; ZwiftDir = "$t\Zwift"; SansMagasin = $true; Silencieux = $true }
function Check($name, $ok) { if (-not $ok) { throw "ECHEC : $name" }; "ok  $name" }
function Read-HostsFile { [IO.File]::ReadAllText("$t\hosts", $l1) }
function Read-CacertFile { [IO.File]::ReadAllText("$t\Zwift\data\cacert.pem", $l1) }
& $s -Action activer @p
Check 'hosts redirige Zwift' ((Read-HostsFile) -match '127\.0\.0\.1 us-or-rly101\.zwift\.com secure\.zwift\.com')
Check 'cacert complété' ((Read-CacertFile) -match 'AUTRE CERT\n-----BEGIN CERTIFICATE')
$a = (Read-HostsFile) + (Read-CacertFile)
& $s -Action activer @p
Check 'relancer ne duplique rien' ($a -ceq ((Read-HostsFile) + (Read-CacertFile)))
& $s -Action desactiver @p
Check 'hosts rendu à l''identique' ((Read-HostsFile) -ceq $hosts)
Check 'cacert rendu à l''identique' ((Read-CacertFile) -ceq "AUTRE CERT`n")
Check 'sauvegarde du hosts' ([IO.File]::ReadAllText("$t\hosts.avant-zoffline", $l1) -ceq $hosts)
$c = New-Object Security.Cryptography.X509Certificates.X509Certificate2 (Join-Path $PSScriptRoot '..\zoffline-cert.pem')
Check 'certificat attendu, sans clé privée' ($c.Thumbprint -eq '9FF8BF63AAB8B21B6A45BAEC612A6DB6531CDE88' -and -not $c.HasPrivateKey)
Remove-Item $t -Recurse -Force
