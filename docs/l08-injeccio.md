# L8 · Injecció i entrades hostils

!!! abstract "En 1 minut"
    Hi ha injecció quan un text que ve de fora acaba **executant-se**. A PowerShell el culpable gairebé sempre és
    `Invoke-Expression`, i gairebé mai no fa falta: les ordres ja accepten les dades com a **paràmetres**.

## Demo

<div class="demo" data-demo="l08-injeccio"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l08-injeccio.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l08-injeccio.txt"
        ```

## Les portes d'entrada

| Porta | Vulnerable | Alternativa |
| --- | --- | --- |
| Executar un text | `Invoke-Expression "Get-Item $x"` | `Get-Item -LiteralPath $x` |
| Crear un bloc des d'un text | `[scriptblock]::Create("… $x")` | `param($x)` i `-ArgumentList` |
| Text amb `$( )` | `ExpandString($plantilla)` | `$plantilla.Replace('{nom}', $nom)` |
| Un altre intèrpret | `cmd /c "dir $x"`, `powershell -Command "… $x"` | Cridar el programa directament: `robocopy $a $b` |
| Filtres | `-Filter "Name -eq '$x'"`, SQL, WQL | Validar `$x`, o paràmetres SQL |
| Rutes | `Join-Path $base $nom` amb `..\` | Llista d'acceptats, o `GetFullPath` i `StartsWith` |

## Opcions dinàmiques sense `Invoke-Expression`

```powershell
$opcions = @{ LiteralPath = $carpeta; File = $true }
if ($recursiu) { $opcions.Recurse = $true }
Get-ChildItem @opcions                          # splatting

$ordre = 'Get-Service'                          # nom d'ordre variable: &, mai iex
if ($ordre -in 'Get-Service', 'Get-Process') { & $ordre }
```

## En remot, amb arguments

```powershell
# MALAMENT: $servei s'enganxa dins del codi que s'executa a l'altre equip
Invoke-Command dc01 ([scriptblock]::Create("Restart-Service $servei"))

# BÉ: viatja com a dada
Invoke-Command dc01 { param($s) Restart-Service -Name $s } -ArgumentList $servei
```

!!! info "I comparar números?"
    A Bash, `[[ $x -gt 5 ]]` pot executar codi. A PowerShell, no: `$x` és una dada i la conversió falla o compara text. L'altre
    perill, comparar com a text, és a la [L3](l03-condicions.md).

!!! danger "🔒 Seguretat: `iex` amb internet"
    `iwr https://… | iex` baixa codi i l'executa sense mirar-lo. Ho fan instal·ladors legítims i també la majoria d'atacs
    («enganxa això a Win+R»). Baixa el fitxer, comprova'n la signatura o el SHA-256, llegeix-lo i després executa'l
    ([L12](l12-qualitat.md)).

## Comprova què has après

??? question "Per què `Get-ChildItem -LiteralPath $carpeta` no és vulnerable encara que hi hagi un `;`?"
    Perquè `$carpeta` ja és un valor. PowerShell no torna a interpretar el seu contingut com a codi.

??? question "Validar amb `StartsWith($base)` és suficient?"
    Cal afegir-hi la barra: `"$base\"`. Si no, `C:\dades-secretes` comença per `C:\dades`.

## Repte

Arregla aquesta funció:

```powershell
function Find-Usuari($Nom) { Invoke-Expression "Get-ADUser -Filter `"Name -like '*$Nom*'`"" }
```

??? success "Solució"
    ```powershell
    function Find-Usuari {
        param([Parameter(Mandatory)][ValidatePattern("^[\p{L}\p{M} '-]{2,40}\z")][string]$Nom)
        $segur = $Nom.Replace("'", "''")          # una cometa dins d'un filtre es duplica
        Get-ADUser -Filter "Name -like '*$segur*'"
    }
    ```
    `\p{L}` accepta lletres amb accent.
