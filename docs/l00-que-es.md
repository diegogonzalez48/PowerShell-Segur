# L0 · Què és PowerShell?

!!! abstract "En 1 minut"
    És un intèrpret d'ordres i un llenguatge de guions on el que circula són **objectes**, no text. N'hi ha dos que
    conviuen al mateix equip: **Windows PowerShell 5.1** (`powershell.exe`), que ve amb Windows, i **PowerShell 7**
    (`pwsh.exe`), que s'instal·la a part i és el que evoluciona.

## Demo

<div class="demo" data-demo="l00-dues-versions"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l00-dues-versions.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l00-dues-versions.txt"
        ```

## Les dues versions

| | Windows PowerShell 5.1 | PowerShell 7.6 LTS |
| --- | --- | --- |
| Programa | `powershell.exe` | `pwsh.exe` |
| Base | .NET Framework 4.8 | .NET 10 |
| Sistemes | Windows | Windows, Linux i macOS |
| Fitxers sense `-Encoding` | ANSI o UTF-16, segons l'ordre | UTF-8 sense BOM |
| Quan | Mòduls antics, JEA, equips on no pots instal·lar res | Tota la resta |

!!! tip "Accents en un guió? Desa'l en UTF-8 **amb BOM**"
    El 5.1 llegeix un `.ps1` sense BOM com si fos ANSI, i `Impressió` es converteix en `ImpressiÃ³`. A VS Code: barra
    inferior → *UTF-8* → *Save with Encoding* → *UTF-8 with BOM*. Tots els guions del curs el porten.

## Instal·lar la 7.6 LTS

```powershell
winget install --id Microsoft.PowerShell --version 7.6.11 --source winget
pwsh -Version
```

Sense `--version`, winget instal·la l'última estàndard, que no és LTS. En un servidor sense winget, baixa l'MSI de la
pàgina oficial de versions de GitHub i comprova'n el SHA-256 amb `Get-FileHash` ([L12](l12-qualitat.md)).

A Linux també n'hi ha (Ubuntu i AlmaLinux), però els laboratoris d'aquest curs són de Windows.

!!! danger "🔒 Seguretat: una versió sense suport és un forat"
    PowerShell 7 **no** s'actualitza sol amb el pegat de Windows si no ho has triat en instal·lar-lo (opció de Microsoft
    Update). La 7.4 i la 7.5 ja no reben pedaços des del 10/11/2026. Busca-les als teus equips:

    ```powershell
    Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\PowerShellCore\InstalledVersions\*' | Select-Object SemanticVersion, InstallLocation
    ```

## Trobar ajuda sense sortir-ne

```powershell
Get-Command -Noun *Firewall*          # quines ordres hi ha?
Get-Help New-NetFirewallRule -Examples
Get-Process | Get-Member              # què porta aquest objecte?
```

Les ordres es diuen **Verb-Nom** (`Get-Service`, `Stop-Process`). `Get-` només llegeix: és segur per explorar.

## Comprova què has après

??? question "Per què un guió amb accents es veu bé a la 7 i malament a la 5.1?"
    Perquè la 5.1 interpreta els fitxers sense BOM com a ANSI. Cal desar-lo en UTF-8 amb BOM.

??? question "Què dona `$nom ?? 'convidat'` al 5.1?"
    Un error de sintaxi. Per als dos: `if ($null -eq $nom) { 'convidat' } else { $nom }`.

## Repte

Escriu una ordre que digui «Cal actualitzar» si el PowerShell que fas servir és un 7 anterior al 7.6.

??? success "Solució"
    ```powershell
    $v = $PSVersionTable.PSVersion
    if ($v.Major -eq 7 -and $v.Minor -lt 6) { 'Cal actualitzar' }
    ```
