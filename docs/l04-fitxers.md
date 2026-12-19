# L4 · Bucles i fitxers

!!! abstract "En 1 minut"
    `foreach` recorre qualsevol llista, i `Import-Csv` converteix un full de càlcul en objectes. I abans de modificar o
    esborrar, **`-WhatIf`**: diu què faria sense fer-ho.

## Demo

<div class="demo" data-demo="l04-fitxers"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l04-fitxers.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l04-fitxers.txt"
        ```

## Els bucles

```powershell
foreach ($s in 'dc01', 'alma01') { Test-Connection $s -Count 1 -Quiet }
1..5 | ForEach-Object { "Intent $_" }
while (-not (Test-Path llest.txt)) { Start-Sleep -Seconds 2 }
'dc01', 'alma01', 'ubu01' | ForEach-Object -Parallel { Test-Connection $_ -Count 1 -Quiet } -ThrottleLimit 5   # només PS 7
```

## Fitxers i carpetes

```powershell
$base = Join-Path $env:ProgramData 'Eines'           # millor que enganxar textos amb \
New-Item -ItemType Directory -Path $base -Force
Get-ChildItem C:\Logs -Recurse -File | Where-Object LastWriteTime -lt (Get-Date).AddDays(-30)
Get-Content app.log -Tail 20 -Wait                         # com tail -f
Copy-Item a.txt b.txt -WhatIf
```

## CSV sense sorpreses

```powershell
Import-Csv usuaris.csv -Delimiter ';' -Encoding UTF8 | ForEach-Object {
    "$($_.usuari) va al grup $($_.departament)"
}
```

Digues sempre el separador i la codificació: l'Excel en català desa amb `;`.

!!! danger "🔒 Seguretat: assajar no és opcional"
    - **`-WhatIf`** ensenya què passaria i **`-Confirm`** ho pregunta. Funcionen a la majoria d'ordres que canvien coses.
    - Comprova la ruta abans d'esborrar recursivament. Amb `$carpeta` buida, `"$carpeta\*"` és `\*`: **l'arrel del disc**.

        ```powershell
        if ([string]::IsNullOrWhiteSpace($carpeta)) { throw 'Falta la carpeta' }
        Remove-Item -Path (Join-Path $carpeta '*') -Recurse -WhatIf
        ```
    - Un CSV és una entrada de fora: valida cada camp abans de crear comptes ([L5](l05-funcions.md)).

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| Totes les columnes en una de sola | El separador és `;` | `-Delimiter ';'` |
| `DirecciÃ³` | Codificació | `-Encoding UTF8` |
| `.Count` dona error o res amb un sol element | No és una llista | `@(…).Count` |

## Comprova què has après

??? question "Què fa `@( )`?"
    Assegura una llista, encara que el resultat sigui un element o cap. Així `.Count` sempre funciona.

??? question "Totes les ordres admeten `-WhatIf`?"
    No. `Get-Command Remove-Item -Syntax` diu si hi és. Els programes externs (`net`, `robocopy`) no en saben res.

## Repte

Esborra els `.tmp` de més de 7 dies d'una carpeta i digues quants MB has alliberat. Fes primer l'assaig.

??? success "Solució"
    ```powershell
    $vells = @(Get-ChildItem -LiteralPath $carpeta -Filter *.tmp -File -Recurse | Where-Object LastWriteTime -lt (Get-Date).AddDays(-7))
    $vells | Remove-Item -WhatIf         # treu -WhatIf quan estiguis segur
    'Alliberats {0:N1} MB' -f (($vells | Measure-Object Length -Sum).Sum / 1MB)
    ```
