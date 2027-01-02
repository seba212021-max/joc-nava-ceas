# Coroana Stelară: pune tot codul și jocul într-un folder gol de pe PC și verifică fiecare fișier.
# Nu scrie peste nimic: dacă folderul nu este gol, se oprește. Pornit din nou pe același folder, doar verifică.
# Pentru teste: STELAR_TEST=1, STELAR_TINTA (folderul), STELAR_COMMIT (versiunea codului), STELAR_IPA_LOCAL (folder cu IPA și sumă), STELAR_TOKEN.
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$proiect = 'seba212021-max/joc-nava-ceas'; $ramura = 'claude/cool-johnson-1s1xpo'; $api = "https://api.github.com/repos/$proiect"
$temp = Join-Path ([IO.Path]::GetTempPath()) ('st-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$antet = @{ 'User-Agent' = 'stelar' }; if ($env:STELAR_TOKEN) { $antet.Authorization = "Bearer $env:STELAR_TOKEN" }
function Ok($t) { Write-Host "  [OK] $t" -ForegroundColor Green }
function Atentie($t) { Write-Host "  [!]  $t" -ForegroundColor Yellow }
function Pas($t) { Write-Host ''; Write-Host $t -ForegroundColor Cyan }
function Semnatura($cale) {
    # aceeași sumă pe care o ține Git pentru fiecare fișier
    $b = [IO.File]::ReadAllBytes($cale); $h = [Text.Encoding]::ASCII.GetBytes("blob $($b.Length)`0"); $s = [Security.Cryptography.SHA1]::Create()
    try { [void]$s.TransformBlock($h, 0, $h.Length, $null, 0); [void]$s.TransformFinalBlock($b, 0, $b.Length); return ([BitConverter]::ToString($s.Hash) -replace '-', '').ToLower() } finally { $s.Dispose() }
}
function Verifica($cod, $versiune) {
    $lista = Invoke-RestMethod -UseBasicParsing -Headers $antet "$api/git/trees/${versiune}?recursive=1"
    if ($lista.truncated) { throw 'lista de fișiere de pe GitHub este incompletă' }
    $lipsa = @(); $toate = @($lista.tree | Where-Object { $_.type -eq 'blob' })   # PowerShell nu deosebește literele mari de mici: numele trebuie să fie clar diferite
    if ($toate.Count -lt 100) { throw "lista de fișiere are doar $($toate.Count) intrări" }
    foreach ($una in $toate) { $cale = Join-Path $cod ($una.path -replace '/', '\'); if (-not (Test-Path -LiteralPath $cale) -or (Semnatura $cale) -ne $una.sha) { $lipsa += $una.path } }
    if ($lipsa.Count) { $lipsa | Select-Object -First 10 | ForEach-Object { Write-Host "       $_" }; throw "$($lipsa.Count) din $($toate.Count) fișiere lipsesc sau sunt diferite de original" }
    Ok "Toate cele $($toate.Count) fișiere sunt identice cu originalul."
}
try {
    Write-Host ''; Write-Host '  COROANA STELARA - tot jocul pe PC' -ForegroundColor DarkYellow
    $tinta = $env:STELAR_TINTA
    if (-not $tinta) {
        Add-Type -AssemblyName System.Windows.Forms; $d = New-Object Windows.Forms.FolderBrowserDialog; $d.Description = 'Alege folderul gol în care pun jocul'; $d.ShowNewFolderButton = $true
        if ($d.ShowDialog() -ne 'OK') { throw 'nu ai ales niciun folder' }; $tinta = $d.SelectedPath
    }
    $cod = Join-Path $tinta 'Cod'; $joc = Join-Path $tinta 'Joc'; $semn = Join-Path $tinta 'versiune.txt'
    if (Test-Path -LiteralPath $semn) {
        Pas 'Jocul este deja aici. Verific fișierele.'; Verifica $cod (Get-Content -Raw -LiteralPath $semn).Trim(); exit 0
    }
    if ((Test-Path -LiteralPath $tinta) -and @(Get-ChildItem -Force -LiteralPath $tinta).Count) { throw "folderul «$tinta» nu este gol. Alege unul gol, ca să nu stric nimic" }
    New-Item -ItemType Directory -Force -Path $temp, $tinta | Out-Null

    Pas '1/3  Codul'
    $versiune = if ($env:STELAR_COMMIT) { $env:STELAR_COMMIT } else { (Invoke-RestMethod -UseBasicParsing -Headers $antet "$api/commits?sha=$ramura&per_page=1")[0].sha }
    $zip = Join-Path $temp 'c.zip'; Invoke-WebRequest -UseBasicParsing "https://codeload.github.com/$proiect/zip/$versiune" -OutFile $zip
    Expand-Archive -Force $zip (Join-Path $temp 'c'); $sursa = (Get-ChildItem -Directory (Join-Path $temp 'c') | Select-Object -First 1).FullName
    Verifica $sursa $versiune
    Copy-Item -Recurse -Force -LiteralPath $sursa -Destination $cod; Verifica $cod $versiune

    Pas '2/3  Jocul pentru ceas'
    New-Item -ItemType Directory -Force -Path $joc | Out-Null; $areJoc = $false
    try {
        $ipa = Join-Path $temp 'CoroanaStelara.ipa'; $de = "https://github.com/$proiect/releases/latest/download"
        if ($env:STELAR_IPA_LOCAL) { Copy-Item (Join-Path $env:STELAR_IPA_LOCAL 'CoroanaStelara.ipa*') $temp }
        else { foreach ($n in 'CoroanaStelara.ipa', 'CoroanaStelara.ipa.sha256') { Invoke-WebRequest -UseBasicParsing "$de/$n" -OutFile (Join-Path $temp $n) } }
        if ((Get-FileHash -Algorithm SHA256 $ipa).Hash -ne ((Get-Content -Raw "$ipa.sha256").Trim() -split '\s+')[0]) { throw 'fișierul descărcat este incomplet' }
        Copy-Item "$ipa*" $joc; $areJoc = $true; Ok 'Jocul este întreg.'
    } catch { Atentie "Codul este complet, dar jocul gata făcut nu a putut fi luat: $($_.Exception.Message)"; Atentie 'Apare pe pagina versiunii după ce trece publicarea. Îl ia apoi și Joc\REINNOIESTE.bat.' }
    foreach ($n in 'REINNOIESTE.bat', 'reinnoieste.ps1') { Copy-Item (Join-Path $cod "instalare\$n") $joc }

    Pas '3/3  Gata'
    Set-Content -Encoding ASCII -LiteralPath $semn $versiune
    Write-Host "  Cod: $cod"; Write-Host "  Joc: $joc"
    Write-Host '  Jocul este pentru Apple Watch: pe PC stă codul și fișierul de instalare. Îl pui pe ceas cu Joc\REINNOIESTE.bat.'
    if (-not $env:STELAR_TEST) { Start-Process explorer.exe "`"$tinta`"" }
    if (-not $areJoc -and $env:STELAR_TEST) { exit 2 }; exit 0
} catch { Write-Host ''; Write-Host "  [X]  Nu am reușit: $($_.Exception.Message)." -ForegroundColor Red; exit 1 }
finally { if (Test-Path -LiteralPath $temp) { Remove-Item -Recurse -Force -LiteralPath $temp -ErrorAction SilentlyContinue } }
