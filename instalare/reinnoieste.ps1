# Coroana Stelară: ia ultimul IPA, verifică PC-ul și telefonul, pregătește WatchBridge pentru semnare și instalare.
# Nu cere și nu salvează parola Apple ID; aceasta se scrie numai în fereastra WatchBridge.
# Pentru teste: STELAR_TEST=1 (nu deschide nimic), STELAR_FOLDER (destinația), STELAR_IPA_LOCAL (folder cu IPA și sumă).
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$repo = 'https://github.com/seba212021-max/joc-nava-ceas/releases/latest/download'
$wbUrl = 'https://github.com/AdminZachary/WatchBridge/releases/download/v0.1.10/watchbridge-windows.zip'
$wbSum = '931e343ef139b33a1bcbc3872c30f1891ad31ffb6cad402ddf46f6e77661526e'
$folder = if ($env:STELAR_FOLDER) { $env:STELAR_FOLDER } else { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Coroana Stelara' }
$ipa = Join-Path $folder 'CoroanaStelara.ipa'; $nota = Join-Path $folder 'ultima-reinnoire.txt'
$temp = Join-Path ([IO.Path]::GetTempPath()) ('stelar-' + [Guid]::NewGuid().ToString('N'))
function Ok($t) { Write-Host "  [OK] $t" -ForegroundColor Green }
function Atentie($t) { Write-Host "  [!]  $t" -ForegroundColor Yellow }
function Pas($t) { Write-Host ''; Write-Host $t -ForegroundColor Cyan }
function Versiune($cale) {
    # Întoarce $null dacă fișierul nu este un IPA întreg, cu aplicația de ceas în el.
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    try { $z = [IO.Compression.ZipFile]::OpenRead($cale) } catch { return $null }
    try { if (@($z.Entries | Where-Object { $_.FullName -eq 'Payload/PhoneHost.app/Watch/WatchApp.app/Info.plist' }).Count -eq 1) { return $true } else { return $null } } finally { $z.Dispose() }
}
try {
    New-Item -ItemType Directory -Force $temp, $folder | Out-Null
    Write-Host ''; Write-Host '  COROANA STELARA - instalare și reînnoire' -ForegroundColor DarkYellow
    Write-Host '  Nu dezinstala jocul: reînnoirea se face peste el, ca să păstrezi progresul.'

    Pas '1/4  Jocul'
    $nou = Join-Path $temp 'CoroanaStelara.ipa'; $suma = "$nou.sha256"
    try {
        if ($env:STELAR_IPA_LOCAL) { Copy-Item (Join-Path $env:STELAR_IPA_LOCAL 'CoroanaStelara.ipa*') $temp }
        else {
            Invoke-WebRequest -UseBasicParsing "$repo/CoroanaStelara.ipa" -OutFile $nou
            Invoke-WebRequest -UseBasicParsing "$repo/CoroanaStelara.ipa.sha256" -OutFile $suma
        }
        $bun = ((Get-Content -Raw $suma).Trim() -split '\s+')[0]
        if ((Get-FileHash -Algorithm SHA256 $nou).Hash -ne $bun) { throw 'fișierul descărcat este incomplet' }
        if (-not (Versiune $nou)) { throw 'fișierul nu conține aplicația de ceas' }
        Move-Item -Force $nou $ipa; Ok 'Am ultima versiune.'
    } catch {
        if ((Test-Path $ipa) -and (Versiune $ipa)) { Atentie "Nu am putut lua ultima versiune ($($_.Exception.Message)). Folosesc copia de pe PC." }
        else { throw "Nu am putut descărca jocul și nu există o copie pe PC. Verifică internetul. ($($_.Exception.Message))" }
    }

    Pas '2/4  Unealta de semnare (WatchBridge)'
    $wbDir = Join-Path $folder 'WatchBridge'; $wb = Join-Path $wbDir 'WatchBridge.exe'; $semn = Join-Path $wbDir 'versiune.txt'
    if (-not (Test-Path $wb) -or -not (Test-Path $semn) -or (Get-Content -Raw $semn).Trim() -ne $wbSum) {
        $zip = Join-Path $temp 'wb.zip'; Invoke-WebRequest -UseBasicParsing $wbUrl -OutFile $zip
        if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne $wbSum) { throw 'WatchBridge descărcat nu are suma așteptată. Nu îl pornesc.' }
        Expand-Archive -Force $zip $wbDir; Set-Content -Encoding ASCII $semn $wbSum
    }
    Ok 'WatchBridge 0.1.10 este pregătit.'

    Pas '3/4  Telefonul și driverele'
    $drv = (Get-Service 'Apple Mobile Device Service' -ErrorAction SilentlyContinue) -or (Get-AppxPackage -Name 'AppleInc.AppleDevices' -ErrorAction SilentlyContinue)
    if ($drv) { Ok 'Driverele Apple sunt instalate.' } else { Atentie 'Lipsesc driverele Apple. Instalează «Apple Devices» din Microsoft Store, apoi pornește din nou scriptul.' }
    $tel = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'USB\VID_05AC*' }).Count -gt 0
    if ($tel) { Ok 'Un dispozitiv Apple este conectat prin cablu.' } else { Atentie 'Nu văd iPhone-ul. Conectează-l prin cablu, deblochează-l și apasă «Ai încredere».' }
    Atentie 'Ceasul nu poate fi verificat din Windows: ține-l deblocat, pe mână, lângă telefon. WatchBridge îl arată când îl găsește.'

    if ($env:STELAR_TEST) { Write-Host '  Mod de test: mă opresc aici.'; exit 0 }

    Pas '4/4  Semnarea și instalarea (aceste clickuri rămân ale tale)'
    try { Set-Clipboard -Value $ipa } catch {}
    Start-Process $wb
    Write-Host '  În fereastra WatchBridge:'
    Write-Host '   1. Alege iPhone-ul. Prima dată: asociază și ceasul, apoi pornește Developer Mode pe el.'
    Write-Host '   2. Conectează-te cu Apple ID-ul (mereu același).'
    Write-Host "   3. Alege fișierul IPA. Calea este deja copiată: apasă Ctrl+V în câmpul «File name», apoi Enter."
    Write-Host "      $ipa" -ForegroundColor White
    Write-Host '   4. Pornește semnarea și instalarea, apoi așteaptă confirmarea pentru iPhone și pentru ceas.'
    Write-Host ''
    if ((Read-Host '  WatchBridge a confirmat instalarea pe ceas? (D/N)') -match '^\s*[dDyY]') {
        $exp = (Get-Date).AddDays(7); $t = "Reînnoit: $(Get-Date -Format 'dd.MM.yyyy HH:mm'). Expiră: $($exp.ToString('dd.MM.yyyy HH:mm'))."
        Set-Content -Encoding UTF8 $nota $t; Ok $t
        Write-Host '  Data este calculată din confirmarea ta. Versiunea instalată se vede în joc, la Setări.'
    } else { Atentie 'Nu am notat reînnoirea. Caută eroarea în INSTALARE.md, la «Cele mai frecvente erori».' }
} catch { Write-Host ''; Write-Host "  $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
finally { Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue }
