# Lab 3 · Delegar amb JEA

| Camp | Valor |
| --- | --- |
| **Objectiu** | Que una persona de suport pugui veure serveis i reiniciar la cua d'impressió, **i res més**, sense ser administradora |
| **Equips** | Una VM Windows Server 2025 **amb instantània feta** |
| **Lliçons** | L5, L8 i L11 |
| **Durada** | 2 h |

!!! warning "Fes-ho amb Windows PowerShell 5.1"
    El punt de connexió es registra al motor que executa l'ordre. Amb la 5.1 (`powershell.exe`, com a administrador) és el
    camí més provat.

## 1. El rol: què pot fer

```powershell title="exemples/lab3-jea/AsixJEA/RoleCapabilities/Suport.psrc"
--8<-- "exemples/lab3-jea/AsixJEA/RoleCapabilities/Suport.psrc"
```

El detall important és el `ValidateSet`: pot fer servir `Restart-Service`, però **només** amb `Spooler`.

## 2. La sessió: qui i com

```powershell title="exemples/lab3-jea/Suport.pssc"
--8<-- "exemples/lab3-jea/Suport.pssc"
```

## 3. Instal·la'l

```powershell
Enable-PSRemoting -Force
cd PowerShell-Segur\exemples\lab3-jea
.\Installa-JEA.ps1 -WhatIf
.\Installa-JEA.ps1                                  # en un domini: -Grup 'EMPRESA\GG_Suport'

New-LocalUser suport1 -Password (Read-Host -AsSecureString 'Contrasenya')
Add-LocalGroupMember -Group 'Remote Management Users' -Member suport1
```

??? example "El guió d'instal·lació"
    ```powershell title="exemples/lab3-jea/Installa-JEA.ps1"
    --8<-- "exemples/lab3-jea/Installa-JEA.ps1"
    ```

## 4. Entra-hi com a suport

```powershell
Enter-PSSession localhost -ConfigurationName Suport -Credential suport1
```

| Prova | Què ha de passar |
| --- | --- |
| `Get-Command` | Una desena d'ordres |
| `Restart-Service Spooler` | Funciona, i `suport1` no és administrador |
| `Restart-Service EventLog` | `does not belong to the set "Spooler"` |
| `Get-Content C:\Windows\win.ini` | `is not recognized` |
| `[IO.File]::Exists('C:\')` | `The syntax is not supported by this runspace` |

Aquestes proves s'executen automàticament a Windows Server 2025 a cada canvi del curs
([`proves/Prova-JEA.ps1`](https://github.com/diegogonzalez48/PowerShell-Segur/blob/main/proves/Prova-JEA.ps1)).

## 5. Llegeix la transcripció

```powershell
Get-ChildItem C:\ProgramData\JEA\Transcripcions -Recurse -File | Select-Object -Last 1 | Get-Content
```

Hi ha el nom de la persona i el del compte virtual que ha fet la feina.

## 🔒 Com es trenca un JEA

| Si permets… | Passa que… |
| --- | --- |
| `*-Service` | `New-Service` crea un servei que executa qualsevol cosa com a SYSTEM |
| `Start-Process`, `Invoke-Command`, `cmd` | Ja és administrador |
| `Add-LocalGroupMember` sense limitar el grup | S'afegeix a *Administradors* |
| `Copy-Item` sense limitar rutes | Se substitueix el fitxer del rol |

Permet **ordres concretes amb valors concrets**.

## Preguntes

1. Per què el mòdul va a `Program Files`?
2. Quina diferència hi ha entre JEA i donar-li la contrasenya d'un administrador «només per a això»?

## Desfer-ho

`.\Installa-JEA.ps1 -Desfes`, o la instantània.
