<#
.SYNOPSIS
    Reprodueix, comprova i grava les demos del curs.
.DESCRIPTION
    Format dels fitxers .demo (una línia, un prefix):
      # text        explicació que surt en pantalla
      $ ordre       ordre que s'executa
      > text        continuació de l'ordre anterior
      ? text        el resultat ha de contenir aquest text (només amb -Prova)
      ?7: / ?5: t   el mateix, només a PowerShell 7 o a Windows PowerShell 5.1
    AVÍS: les ordres es creen amb [scriptblock]::Create. Aquí és acceptable perquè els .demo són codi
    del repositori, no dades d'un usuari. La lliçó L8 explica per què gairebé mai no s'ha de fer.
.EXAMPLE
    .\demo.ps1 l08          pas a pas: Retorn escriu l'ordre, Retorn l'executa
.EXAMPLE
    .\demo.ps1 -Auto l08    va sola, amb pauses per llegir
.EXAMPLE
    .\demo.ps1 -Prova       comprova els resultats de totes
.EXAMPLE
    .\demo.ps1 -Grava ..\..\docs\demos
#>
[CmdletBinding(DefaultParameterSetName = 'Manual')]
param(
    [Parameter(Position = 0)][ValidatePattern('^[a-z0-9-]*$')][string]$Demo = '',
    [Parameter(ParameterSetName = 'Auto')][switch]$Auto,
    [Parameter(ParameterSetName = 'Prova')][switch]$Prova,
    [Parameter(ParameterSetName = 'Grava')][string]$Grava,
    [Parameter(ParameterSetName = 'Llista')][switch]$Llista,
    [Parameter(ParameterSetName = 'Intern')][switch]$Intern      # ús del mateix guió: escriu marques entre passos
)

$utf8 = New-Object System.Text.UTF8Encoding $false
try { [Console]::OutputEncoding = $utf8 } catch { Write-Verbose 'Sense consola' }
$OutputEncoding = $utf8

function Read-Demo([string]$Cami) {
    $passos = New-Object System.Collections.Generic.List[object]
    foreach ($linia in [IO.File]::ReadAllLines($Cami)) {
        $ultim = if ($passos.Count) { $passos[$passos.Count - 1] }
        if ($linia -match '^> ?(.*)$' -and $ultim -and $ultim.Tipus -eq 'ordre') { $ultim.Text += "`n" + $Matches[1] }
        elseif ($linia -match '^# (.*)$') { $passos.Add([pscustomobject]@{ Tipus = 'text'; Text = $Matches[1]; Versio = '' }) }
        elseif ($linia -match '^\$ (.*)$') { $passos.Add([pscustomobject]@{ Tipus = 'ordre'; Text = $Matches[1]; Versio = '' }) }
        elseif ($linia -match '^\?([57])?:? (.*)$') { $passos.Add([pscustomobject]@{ Tipus = 'espera'; Text = $Matches[2]; Versio = $Matches[1] }) }
        elseif ($linia.Trim()) { throw "Línia no vàlida a ${Cami}: $linia" }
    }
    , $passos
}

$fitxers = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter "$Demo*.demo" | Sort-Object Name)
if (-not $fitxers) { throw "No trobo la demo: $Demo" }

if ($Llista) {
    foreach ($f in $fitxers) { '{0,-18} {1}' -f $f.BaseName, (Read-Demo $f.FullName)[0].Text }
    return
}

# --- Comprovar i gravar: cada demo s'executa en un PowerShell nou i net ---------------------------
if ($Prova -or $Grava) {
    $motor = (Get-Process -Id $PID).Path
    $versio = "$($PSVersionTable.PSVersion.Major)"
    $nomVersio = if ($versio -eq '5') { 'Windows PowerShell 5.1' } else { "PowerShell $($PSVersionTable.PSVersion)" }
    $fallades = 0
    foreach ($f in $fitxers) {
        Write-Host "=== $($f.BaseName) ($nomVersio)"
        $passos = Read-Demo $f.FullName
        $sortides = @{}
        $actual = -1
        & $motor -NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File $PSCommandPath $f.BaseName -Intern 2>&1 |
            ForEach-Object {
                $linia = "$_"
                if ($linia -match '^@@(\d+)$') { $actual = [int]$Matches[1]; $sortides[$actual] = New-Object System.Collections.Generic.List[string] }
                elseif ($actual -ge 0) { $sortides[$actual].Add(($linia -replace "$([char]27)\[[0-9;]*m", '')) }
            }
        for ($i = 0; $i -lt $passos.Count; $i++) {
            if ($passos[$i].Tipus -eq 'ordre') { $anterior = $i }
            if ($passos[$i].Tipus -ne 'espera' -or ($passos[$i].Versio -and $passos[$i].Versio -ne $versio)) { continue }
            # Els missatges d'error es parteixen en línies: es compara sense espais ni salts.
            $obtingut = ($sortides[$anterior] -join '') -replace '[\s|]', ''
            if ($obtingut.Contains(($passos[$i].Text -replace '[\s|]', ''))) { Write-Host "   ok     $($passos[$i].Text)" }
            else {
                $fallades++
                Write-Host "   FALLA  $($passos[$anterior].Text)`n          esperava: $($passos[$i].Text)"
                $sortides[$anterior] | ForEach-Object { Write-Host "          | $_" }
            }
        }
        if (-not $Grava) { continue }

        # Gravació: la sortida és la real; el ritme del teclat i de les pauses el posem nosaltres.
        $e = [char]27
        $hora = 0.3
        $events = New-Object System.Collections.Generic.List[string]
        $pla = New-Object System.Text.StringBuilder
        $afegeix = {
            param([string]$Text, [double]$Espera)
            $json = ConvertTo-Json -Compress -InputObject $Text
            $events.Add(('[{0},"o",{1}]' -f $hora.ToString('0.000', [cultureinfo]::InvariantCulture), $json))
            [void]$pla.Append(($Text -replace "$e\[[0-9;]*m", '' -replace "`r", ''))
            $hora + $Espera
        }
        for ($i = 0; $i -lt $passos.Count; $i++) {
            $p = $passos[$i]
            if ($p.Tipus -eq 'text') { $hora = & $afegeix "`r`n$e[1m# $($p.Text)$e[0m`r`n" 1.8 }
            elseif ($p.Tipus -eq 'ordre') {
                $hora = & $afegeix "$e[36mPS C:\lab>$e[0m " 0.3
                foreach ($c in ($p.Text -replace "`n", "`r`n>> ").ToCharArray()) { $hora = & $afegeix "$c" 0.025 }
                $hora = & $afegeix "`r`n" 0.35
                foreach ($l in $sortides[$i]) { $hora = & $afegeix "$l`r`n" 0.02 }
                $hora += 1.7
            }
        }
        $hora = & $afegeix '' 0
        $carpeta = Join-Path $Grava "ps$versio"
        [void](New-Item -ItemType Directory -Force -Path $carpeta)
        $carpeta = (Resolve-Path -LiteralPath $carpeta).ProviderPath
        $cap = ConvertTo-Json -Compress ([ordered]@{ version = 2; width = 100; height = 26; title = "$($f.BaseName) · $nomVersio" })
        [IO.File]::WriteAllText((Join-Path $carpeta "$($f.BaseName).cast"), ((@($cap) + $events) -join "`n") + "`n", $utf8)
        [IO.File]::WriteAllText((Join-Path $carpeta "$($f.BaseName).txt"), $pla.ToString().Trim() + "`n", $utf8)
    }
    Write-Host "`n$($fitxers.Count) demos, $fallades comprovacions fallades"
    exit [int]($fallades -gt 0)
}

# --- Executar ------------------------------------------------------------------------------------
if ($fitxers.Count -gt 1) { throw "Tria'n una: $($fitxers.BaseName -join ', ')" }
$laboratori = Join-Path ([IO.Path]::GetTempPath()) ('demo-' + [guid]::NewGuid())
[void](New-Item -ItemType Directory -Path $laboratori)
Push-Location -LiteralPath $laboratori
[Environment]::CurrentDirectory = $laboratori
if ($PSVersionTable.PSVersion.Major -ge 7 -and $Intern) { $PSStyle.OutputRendering = 'PlainText' }
$ProgressPreference = 'SilentlyContinue'
$motor = (Get-Process -Id $PID).Path          # les demos que obren un altre PowerShell fan servir el mateix
$demoPassos = Read-Demo $fitxers[0].FullName
try {
    for ($demoPas = 0; $demoPas -lt $demoPassos.Count; $demoPas++) {
        $demoTipus = $demoPassos[$demoPas].Tipus
        $demoText = $demoPassos[$demoPas].Text
        if ($demoTipus -eq 'text' -and -not $Intern) {
            Write-Host "`n# $demoText" -ForegroundColor White
            if ($Auto) { Start-Sleep -Seconds 2 }
        }
        if ($demoTipus -ne 'ordre') { continue }
        if ($Intern) { Write-Host "@@$demoPas" }
        else {
            Write-Host 'PS C:\lab> ' -ForegroundColor Cyan -NoNewline
            if ($Auto) { foreach ($demoLletra in $demoText.ToCharArray()) { Write-Host $demoLletra -NoNewline; Start-Sleep -Milliseconds 25 }; Write-Host '' }
            else { [void][Console]::ReadKey($true); Write-Host $demoText -NoNewline; [void][Console]::ReadKey($true); Write-Host '' }
        }
        # Amb «.» s'executa en aquest mateix àmbit: les variables es conserven entre passos.
        try { . ([scriptblock]::Create($demoText)) 2>&1 | Out-String -Stream -Width 99 | ForEach-Object { Write-Host $_.TrimEnd() } }
        catch { ($_ | Out-String -Stream -Width 99) | ForEach-Object { Write-Host $_.TrimEnd() } }
        if ($Auto) { Start-Sleep -Seconds 2 }
    }
}
finally {
    Pop-Location
    [Environment]::CurrentDirectory = $PSScriptRoot
    Remove-Item -LiteralPath $laboratori -Recurse -Force -ErrorAction SilentlyContinue
}
exit 0
