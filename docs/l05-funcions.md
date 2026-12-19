# L5 · Funcions

!!! abstract "En 1 minut"
    Amb `[CmdletBinding()]` i uns quants atributs, una funció teva es comporta com una ordre de Microsoft: té ajuda, valida
    els paràmetres **abans** d'executar res i admet `-WhatIf`. La validació no l'has de programar: la declares.

## Demo

<div class="demo" data-demo="l05-funcions"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l05-funcions.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l05-funcions.txt"
        ```

## Validar declarant

| Atribut | Accepta |
| --- | --- |
| `[Parameter(Mandatory)]` | Obligatori |
| `[ValidateSet('alta', 'baixa')]` | Només aquests valors (i els completa amb Tab) |
| `[ValidateRange(1, 65535)]` | Números dins d'un marge |
| `[ValidatePattern('^[a-z]{2,20}\z')]` | Textos amb aquesta forma |
| `[ValidateLength(1, 50)]` | Llargada |
| `[ValidateScript({ Test-Path -LiteralPath $_ })]` | El que digui el bloc |
| `[int]`, `[ipaddress]`, `[datetime]` | El tipus ja valida |

## L'esquelet

```powershell
function Set-Departament {
    <#
    .SYNOPSIS
        Canvia el departament d'un usuari.
    .EXAMPLE
        Set-Departament -Usuari anna.puig -Departament Vendes -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidatePattern('^[a-z]+\.[a-z]+\z')][string]$Usuari,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateSet('Vendes', 'Direcció', 'Suport')][string]$Departament
    )
    process {
        if ($PSCmdlet.ShouldProcess($Usuari, "Canviar a $Departament")) {
            Set-ADUser -Identity $Usuari -Department $Departament
        }
    }
}
Import-Csv canvis.csv | Set-Departament -WhatIf
```

Amb `ValueFromPipelineByPropertyName`, les columnes del CSV omplen soles els paràmetres que es diuen igual.

!!! warning "Tot el que no reculls és part del resultat"
    En una funció, `New-Item` o `$llista.Add()` poden tornar coses que no esperaves. Descarta-les amb `[void](…)` o `$null = …`.
    I no facis servir `Write-Host` per al resultat: qui et crida no el podrà recollir.

!!! danger "🔒 Seguretat: `\z`, no `$`"
    En les expressions de .NET, `$` també accepta un salt de línia al final: ``"anna`n"`` passa `^[a-z]+$`. Per validar, tanca amb
    **`\z`**. I recorda que `-match` i `ValidatePattern` no distingeixen majúscules.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Mi-Funcio(1, 2)` rep una llista en `$a` i res en `$b` | Sintaxi d'altres llenguatges | `Mi-Funcio 1 2` |
| La funció torna elements de més | Sortides no recollides | `[void]` |
| Amb la canonada només tracta l'últim | Falta `process { }` | Afegir-lo |

## Comprova què has après

??? question "Quan s'executa la validació dels paràmetres?"
    Abans del cos de la funció. Si falla, no s'ha fet res.

??? question "Què has de fer perquè `-WhatIf` funcioni?"
    `SupportsShouldProcess` i embolcallar cada canvi amb `if ($PSCmdlet.ShouldProcess(…))`.

## Repte

Funció `Test-Port` amb un equip i un port validats, que torni un objecte amb `Equip`, `Port` i `Obert`.

??? success "Solució"
    ```powershell
    function Test-Port {
        [CmdletBinding()]
        param(
            [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9.-]{1,253}\z')][string]$Equip,
            [Parameter(Mandatory)][ValidateRange(1, 65535)][int]$Port
        )
        $client = [Net.Sockets.TcpClient]::new()
        try { $obert = $client.ConnectAsync($Equip, $Port).Wait(2000) } catch { $obert = $false } finally { $client.Dispose() }
        [pscustomobject]@{ Equip = $Equip; Port = $Port; Obert = $obert }
    }
    ```
