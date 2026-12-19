# L7 · Errors

!!! abstract "En 1 minut"
    Hi ha dos tipus d'errors. Els que **aturen** i els que només **avisen i continuen**, que són la majoria. Un `try` no captura
    els segons. Amb `$ErrorActionPreference = 'Stop'` al principi del guió, tots aturen.

## Demo

<div class="demo" data-demo="l07-errors"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l07-errors.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l07-errors.txt"
        ```

## Les dues línies del principi

```powershell
Set-StrictMode -Version Latest          # una variable mal escrita és un error, no un buit
$ErrorActionPreference = 'Stop'         # tots els errors aturen i es poden capturar
```

## `try`, `catch`, `finally`

```powershell
$temporal = New-TemporaryFile
try {
    Invoke-WebRequest $url -OutFile $temporal
    Expand-Archive $temporal -DestinationPath $desti
}
catch [System.Net.Http.HttpRequestException] { Write-Error "Xarxa: $($_.Exception.Message)" }
catch { Write-Error "Línia $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)" }
finally { Remove-Item -LiteralPath $temporal }           # s'executa sempre
```

Dins del `catch`, `$_` és l'error. Un `catch { }` buit amaga el problema: no en facis mai.

## Els programes externs són a part

```powershell
robocopy $a $b /MIR
if ($LASTEXITCODE -ge 8) { throw "robocopy ha fallat: $LASTEXITCODE" }   # robocopy: menys de 8 és correcte
```

`$ErrorActionPreference` no els afecta. A la 7 hi ha `$PSNativeCommandUseErrorActionPreference = $true`, que els tracta com a
errors; a la 5.1 l'has de mirar tu, com a la demo.

## Codis de sortida

```powershell
exit 2        # per a tasques programades, CI i altres programes
```

!!! danger "🔒 Seguretat: fallar tancat"
    Si no pots comprovar un permís, la resposta és **no**.

    ```powershell
    # MALAMENT: si no es pot llegir la llista, $bloquejats és buit i tothom entra
    $bloquejats = Get-Content bloquejats.txt -ErrorAction SilentlyContinue
    if ($usuari -notin $bloquejats) { 'entra' }

    # BÉ: sense llista, el guió s'atura
    $bloquejats = Get-Content bloquejats.txt -ErrorAction Stop
    ```

    Per això l'auditor del [lab 1](labs/lab1-auditor.md) distingeix `OK` de `--` (no ho he pogut comprovar).

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| El `catch` no s'executa mai | Error que no atura | `-ErrorAction Stop` |
| El guió diu «fet» i no ha fet res | Programa extern que ha fallat | Mirar `$LASTEXITCODE` |
| `cannot be found on this object` amb StrictMode | La propietat no existeix | `$obj.PSObject.Properties['Nom']` |

## Comprova què has après

??? question "Per què el primer `try` de la demo no captura l'error?"
    `Get-Item` dona un error que no atura. Cal `-ErrorAction Stop`.

??? question "Quan s'executa `finally`?"
    Sempre: si va bé, si falla i amb Ctrl+C.

## Repte

Copia una llista de fitxers: si un falla, continua amb els altres, i al final acaba amb codi 1 si n'ha fallat algun.

??? success "Solució"
    ```powershell
    $fallats = 0
    foreach ($f in $fitxers) {
        try { Copy-Item -LiteralPath $f -Destination $desti -ErrorAction Stop }
        catch { Write-Warning "${f}: $($_.Exception.Message)"; $fallats++ }
    }
    exit [int]($fallats -gt 0)
    ```
