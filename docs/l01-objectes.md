# L1 · Objectes i canonada

!!! abstract "En 1 minut"
    `Get-Service` no torna línies: torna **serveis**, amb propietats (`Status`, `Name`) i accions. Per això aquí no es
    retallen columnes com a Bash: es demana la propietat pel nom. El que veus en pantalla només és un dibuix.

## Demo

<div class="demo" data-demo="l01-objectes"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l01-objectes.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l01-objectes.txt"
        ```

## Les cinc ordres de la canonada

| Ordre | Què fa | Exemple |
| --- | --- | --- |
| `Where-Object` | Filtra | `Where-Object Status -eq 'Running'` |
| `Select-Object` | Tria propietats o els primers | `Select-Object -First 5 Name, Id` |
| `Sort-Object` | Ordena | `Sort-Object CPU -Descending` |
| `Group-Object` | Agrupa i compta | `Group-Object Status -NoElement` |
| `ForEach-Object` | Fa alguna cosa amb cada un | `ForEach-Object { $_.Name }` |

`$_` és l'objecte que passa en aquell moment. Dues maneres d'escriure el filtre:

```powershell
Get-Service | Where-Object Status -eq 'Running'                                  # una condició
Get-Service | Where-Object { $_.Status -eq 'Running' -and $_.Name -like 'Win*' } # més d'una
```

## Filtra com més a l'esquerra, millor

```powershell
Get-ChildItem C:\Windows -Filter *.log           # el disc només torna els .log
Get-ChildItem C:\Windows | Where-Object Extension -eq '.log'   # els porta tots i després tria
```

Amb milers d'usuaris de l'AD o milions d'esdeveniments, la diferència és de minuts.

## Treure'n un resultat

```powershell
Get-Service | Select-Object Name, Status | Export-Csv serveis.csv -NoTypeInformation -Encoding UTF8
Get-Service | Select-Object Name, Status | ConvertTo-Json
Get-Service | Format-Table Name, Status -AutoSize      # només per mirar; sempre al final
```

!!! danger "🔒 Seguretat: CSV que executa coses"
    Si exportes noms que escriuen altres persones i algú obre el CSV amb Excel, una cel·la que comença per `=`, `+`, `-` o
    `@` es llegeix com a **fórmula**. Posa-hi una cometa simple al davant, o lliura'l en un altre format.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| El CSV surt ple de `Microsoft.PowerShell.Commands.Internal.Format…` | `Format-Table` abans d'`Export-Csv` | `Select-Object` en lloc de `Format-Table` |
| Una propietat surt buida | El nom de la columna no és el de la propietat (`CPU(s)` és `CPU`) | `Get-Member` |
| Falten dades, surten `…` | La taula no hi cap | `Format-List` |

## Comprova què has après

??? question "Per què `Format-Table` va sempre al final?"
    Perquè converteix els objectes en instruccions de dibuix. Després ja no hi ha propietats per filtrar.

??? question "Com saps quines propietats té un objecte?"
    `… | Get-Member`, o `… | Select-Object -First 1 *` per veure'n també els valors.

## Repte

Mostra els 5 processos que fan servir més memòria, amb el nom, el PID, els MB i l'empresa que els ha fet.

??? success "Solució"
    ```powershell
    Get-Process | Sort-Object WorkingSet64 -Descending |
      Select-Object -First 5 Name, Id, @{ n = 'MB'; e = { [int]($_.WorkingSet64 / 1MB) } }, Company
    ```
