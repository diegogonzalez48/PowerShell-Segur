# L9 · Secrets

!!! abstract "En 1 minut"
    Una contrasenya no va mai dins del guió ni als arguments. Windows té una manera còmoda de desar-la: **DPAPI**, que la
    xifra per a **un usuari i un equip**. Però el millor secret és el que no existeix: un compte gestionat pel domini (gMSA).

## Demo

<div class="demo" data-demo="l09-secrets"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l09-secrets.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l09-secrets.txt"
        ```

## D'on treure la credencial

| Situació | Solució |
| --- | --- |
| Hi ha una persona | `Get-Credential` |
| Tasca programada o servei en un domini | **gMSA**: la contrasenya la gestiona l'AD i ningú la sap |
| Tasca sense domini, al mateix equip | `Export-Clixml` (DPAPI), creat **amb el mateix usuari** que la farà servir |
| Diversos secrets | Mòdul SecretManagement amb un magatzem (SecretStore, KeePass, un de corporatiu) |
| CI | Els secrets de la plataforma, per variable d'entorn |

```powershell
# Un sol cop, amb l'usuari de la tasca:
Get-Credential copia | Export-Clixml C:\ProgramData\Copia\cred.xml

# Dins del guió:
$cred = Import-Clixml C:\ProgramData\Copia\cred.xml
New-PSDrive -Name K -PSProvider FileSystem -Root \\nas01\copies -Credential $cred
```

!!! warning "A Linux no hi ha DPAPI"
    Allà, `Export-Clixml` desa la contrasenya **sense xifrar**.

## SecretManagement

```powershell
Install-PSResource Microsoft.PowerShell.SecretManagement, Microsoft.PowerShell.SecretStore
Register-SecretVault -Name Curs -ModuleName Microsoft.PowerShell.SecretStore -DefaultVault
Set-Secret -Name nas01 -Secret (Get-Credential copia)
Get-Secret nas01
```

El guió només sap el **nom** del secret. Es pot canviar de magatzem sense tocar-lo.

!!! danger "🔒 Seguretat: què protegeix cada cosa"
    - **`SecureString` no és un cofre.** A la demo es desfà en una línia. Serveix perquè no surti per accident en pantalla.
    - **`ConvertTo-SecureString 'clau' -AsPlainText -Force`** en un guió és una contrasenya escrita al codi.
    - **DPAPI** protegeix d'altres usuaris i d'una còpia del fitxer, no d'un programa que s'executi amb el teu compte.
    - **L'historial**: PSReadLine desa el que escrius. Mira'l: `(Get-PSReadLineOption).HistorySavePath`.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Key not valid for use in specified state` | El fitxer el va crear un altre usuari o equip | Tornar-lo a crear amb l'usuari de la tasca |
| Funciona a mà i no a la tasca programada | La tasca va amb un altre compte | El mateix |

## Comprova què has après

??? question "Un atacant copia `cred.xml` al seu portàtil. Pot llegir la contrasenya?"
    Amb això sol, no: la clau de DPAPI és a l'equip i el perfil d'origen. Si executa codi amb el teu usuari allà, sí.

??? question "Per què una gMSA és millor que `Export-Clixml`?"
    No hi ha cap contrasenya per desar, la canvia el domini i només la poden fer servir els equips autoritzats.

## Repte

Busca contrasenyes escrites als guions d'una carpeta.

??? success "Solució"
    ```powershell
    Get-ChildItem C:\Scripts -Recurse -Include *.ps1, *.psm1, *.bat, *.cmd |
      Select-String -Pattern '(password|contrasenya|clau|pwd)\s*=\s*[''"][^''"]+[''"]', 'AsPlainText', 'net use .*/user:'
    ```
