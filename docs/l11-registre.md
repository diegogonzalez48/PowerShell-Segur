# L11 · Registre, remot i JEA

!!! abstract "En 1 minut"
    Windows pot desar **tot el codi de PowerShell** que s'executa, fins i tot l'amagat. Activa-ho. I per administrar en remot,
    no facis administradors: amb **JEA**, una persona de suport pot reiniciar la cua d'impressió i res més.

## Demo

<div class="demo" data-demo="l11-registre"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l11-registre.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l11-registre.txt"
        ```

## Els tres registres

| Registre | Què desa | On |
| --- | --- | --- |
| **Blocs de codi** | El codi, ja desxifrat | Esdeveniment 4104 |
| **Mòduls** | Cada ordre amb els paràmetres | Esdeveniment 4103 |
| **Transcripció** | Ordres i resultats, en text | Una carpeta, millor de xarxa i només d'escriptura |

Es posen per directiva: *Configuració de l'equip → Plantilles administratives → Components de Windows → Windows PowerShell*.
En una VM de proves:

```powershell
$clau = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging'
New-Item $clau -Force | Set-ItemProperty -Name EnableScriptBlockLogging -Value 1
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-PowerShell/Operational'; Id = 4104 } -MaxEvents 5
```

PowerShell 7 té **la seva** directiva i el seu registre (`PowerShellCore/Operational`). Si només configures la de Windows
PowerShell, el que s'executi amb `pwsh` no queda registrat.

!!! danger "🔒 Seguretat: el registre també llegeix secrets"
    Una contrasenya escrita en una ordre queda al 4104 i a la transcripció. Limita qui els pot llegir i fes servir el que has
    après a la [L9](l09-secrets.md).

## Administrar en remot

```powershell
Enter-PSSession dc01                                             # WinRM, amb Kerberos dins del domini
Invoke-Command dc01, fs01 { Get-HotFix | Sort-Object InstalledOn | Select-Object -Last 1 }
Enter-PSSession -HostName alma01 -UserName admin                 # per SSH, amb PowerShell 7
```

| Fes | No facis |
| --- | --- |
| Kerberos, o HTTPS (5986) fora del domini | `TrustedHosts = *` |
| Permetre WinRM només des de la xarxa de gestió | Obrir-lo a tothom |
| JEA per a tasques concretes | Afegir gent a *Administradors* |
| `-Credential` quan calgui un segon salt | CredSSP, que deixa la contrasenya a l'equip remot |

## JEA en tres peces

1. **Fitxer de rol** (`.psrc`): quines ordres i amb quins valors.
2. **Fitxer de sessió** (`.pssc`): qui té quin rol, amb un compte virtual i transcripció.
3. **Registre**: `Register-PSSessionConfiguration`.

Ho muntaràs al [lab 3](labs/lab3-jea.md).

## Comprova què has après

??? question "Un atacant executa una ordre amb `-EncodedCommand`. Què veuràs al 4104?"
    El codi ja descodificat: el registre es fa quan el motor rep el bloc.

??? question "Per què JEA fa servir un compte virtual?"
    Perquè la persona no necessita cap privilegi propi. El compte existeix només durant la sessió.

## Repte

Busca al registre 4104 blocs que continguin `FromBase64String`, `DownloadString` o `Invoke-Expression`.

??? success "Solució"
    ```powershell
    Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-PowerShell/Operational'; Id = 4104 } -ErrorAction SilentlyContinue |
      Where-Object Message -match 'FromBase64String|DownloadString|Invoke-Expression|\biex\b' |
      Select-Object TimeCreated, UserId, @{ n = 'Inici'; e = { $_.Message.Substring(0, [Math]::Min(120, $_.Message.Length)) } }
    ```
    La teva pròpia cerca també hi sortirà: conté les paraules que busques.
