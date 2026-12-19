# L6 · Registres i esdeveniments

!!! abstract "En 1 minut"
    Windows desa el que passa en **esdeveniments** amb un número (4625 és un accés fallit). `Get-WinEvent` els llegeix, i el
    detall es treu **pel nom del camp**, no retallant el missatge.

## Demo

<div class="demo" data-demo="l06-esdeveniments"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l06-esdeveniments.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l06-esdeveniments.txt"
        ```

## Els números que has de conèixer

| Registre | Id | Què vol dir |
| --- | --- | --- |
| Security | 4624 / 4625 | Accés correcte / fallit |
| Security | 4672 | Sessió amb privilegis especials |
| Security | 4720, 4728, 4732 | Compte creat; afegit a un grup global o local |
| Security | 1102 | **S'ha esborrat el registre** |
| System | 7045 | Servei nou instal·lat |
| Microsoft-Windows-PowerShell/Operational | 4104 | Bloc de codi executat |

El registre Security només el llegeix un administrador o un membre del grup *Event Log Readers*.

## Filtrar a l'origen

```powershell
$filtre = @{
    LogName   = 'Security'
    Id        = 4625
    StartTime = (Get-Date).AddHours(-24)
}
Get-WinEvent -FilterHashtable $filtre -MaxEvents 500
```

`Get-WinEvent -LogName Security | Where-Object …` els llegeix **tots** abans de triar. `Get-EventLog` és antic i a la 7 no hi és.

## Llegir els camps pel nom

```powershell
$camps = @{}
([xml]$e.ToXml()).Event.EventData.Data | ForEach-Object { $camps[$_.Name] = $_.'#text' }
$camps.TargetUserName; $camps.IpAddress; $camps.LogonType
```

| Tipus d'accés | Significat |
| --- | --- |
| 2 | Al teclat de l'equip |
| 3 | Per la xarxa (SMB, o RDP amb NLA quan falla) |
| 5 | Servei |
| 10 | Escriptori remot |

!!! danger "🔒 Seguretat: el missatge enganya"
    El text de `Message` canvia amb l'idioma de Windows, i conté el nom d'usuari que **ha escrit l'atacant**, que hi pot posar
    una IP falsa. Els camps de l'XML no es barregen. Al [lab 2](labs/lab2-deteccio.md) en faràs un detector.

    I un registre que només és a l'equip atacat es pot esborrar. Envia'ls fora: *Windows Event Forwarding*, Wazuh o Splunk.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `No events were found` com a error | No hi ha resultats | `-ErrorAction SilentlyContinue` i mirar si és buit |
| `Attempted to perform an unauthorized operation` | Cal administrador | Consola elevada |
| No hi ha 4625 | L'auditoria és desactivada | `auditpol /get /category:*` |

## Comprova què has après

??? question "Veus un 1102 a les 3 de la matinada. Què vol dir?"
    Algú amb privilegis ha esborrat el registre de seguretat. Si no és una tasca coneguda, és un incident.

??? question "Per què no s'ha de fer `$e.Message -split`?"
    Perquè depèn de l'idioma i conté text controlat per l'atacant.

## Repte

Llista els serveis instal·lats els últims 30 dies amb el nom i el programa que executen.

??? success "Solució"
    ```powershell
    Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 7045; StartTime = (Get-Date).AddDays(-30) } -ErrorAction SilentlyContinue |
      ForEach-Object {
        $c = @{}; ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $c[$_.Name] = $_.'#text' }
        [pscustomobject]@{ Hora = $_.TimeCreated; Servei = $c.ServiceName; Programa = $c.ImagePath }
      }
    ```
