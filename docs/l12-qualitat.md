# L12 · Mòduls i qualitat

!!! abstract "En 1 minut"
    Quan un guió creix, es converteix en un **mòdul**. Abans de publicar-lo: **PSScriptAnalyzer** (errors coneguts), **Pester**
    (fa el que ha de fer?) i una persona que el llegeixi.

## Demo

<div class="demo" data-demo="l12-qualitat"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l12-qualitat.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l12-qualitat.txt"
        ```

## Un mòdul

```text
Auditor\
├── Auditor.psd1     manifest: versió, autor, què s'exporta
└── Auditor.psm1     les funcions
```

```powershell
New-ModuleManifest Auditor.psd1 -RootModule Auditor.psm1 -ModuleVersion 1.0.0 -FunctionsToExport Get-AuditoriaWindows
Import-Module .\Auditor.psd1
```

Exporta els noms un per un, mai `*`. Al [lab 1](labs/lab1-auditor.md) el mateix mòdul serveix per a la consola i, al
[lab 5](gui/lab5-finestra.md), per a la finestra.

## PSScriptAnalyzer

```powershell
Install-PSResource PSScriptAnalyzer, Pester
Invoke-ScriptAnalyzer -Path . -Recurse -Severity Warning, Error
```

Al contrari que ShellCheck amb `eval`, **sí** que avisa d'`Invoke-Expression` i de contrasenyes en text. No veu, en canvi, una
ruta amb `..\`, un `cmd /c` amb dades de fora ni una llista mal comparada.

## Pester: proves que es llegeixen

```powershell
Describe 'Auditor' {
    It 'MAL si un perfil del tallafocs és apagat' {
        Mock -ModuleName Auditor Get-NetFirewallProfile { [pscustomobject]@{ Name = 'Public'; Enabled = 'False' } }
        (Get-AuditoriaWindows -Nom Tallafocs).Estat | Should -Be 'MAL'
    }
}
```

`Mock` substitueix una ordre per una de mentida: es pot provar què passa amb el tallafocs apagat **sense apagar-lo**. Les
proves del curs són a [`proves/Curs.Tests.ps1`](https://github.com/diegogonzalez48/PowerShell-Segur/blob/main/proves/Curs.Tests.ps1).

!!! danger "🔒 Seguretat: instal·lar mòduls d'altri"
    - La PowerShell Gallery és oberta: qualsevol hi publica. Mira l'autor, les descàrregues i el **nom exacte** (hi ha noms
      gairebé iguals fets per enganyar).
    - Fixa la versió: `Install-PSResource Pester -Version 5.9.0`. Baixa'l sense instal·lar amb `Save-PSResource` i llegeix-lo.
    - A l'organització, un repositori intern amb els mòduls revisats.

## Llista de comprovació abans de publicar

- [ ] `Set-StrictMode -Version Latest` i `$ErrorActionPreference = 'Stop'`
- [ ] Paràmetres amb tipus i validació; patrons tancats amb `\z`
- [ ] Cap `Invoke-Expression`, cap `cmd /c` amb dades de fora, cap secret al codi
- [ ] `-LiteralPath` amb noms que no has escrit tu
- [ ] `-WhatIf` en tot el que canvia alguna cosa
- [ ] `$LASTEXITCODE` després de cada programa extern
- [ ] Torna objectes, no text; ajuda amb exemples
- [ ] PSScriptAnalyzer net i proves passades a la 7.6 i a la 5.1
- [ ] Desat en UTF-8 amb BOM, i signat si l'organització ho demana

## Comprova què has après

??? question "Què aporta `Mock`?"
    Provar casos difícils o perillosos sense tocar el sistema, i sempre amb el mateix resultat.

??? question "Un mòdul de la Gallery té la signatura vàlida. Ja és de fiar?"
    Saps qui l'ha publicat i que no s'ha alterat. Encara has de decidir si confies en aquella persona.

## Repte

Escriu una prova de Pester per a la funció `Test-Acces` de la [L3](l03-condicions.md) que comprovi que un administrador
**bloquejat** no entra.

??? success "Solució"
    ```powershell
    Describe 'Test-Acces' {
        It 'un admin bloquejat no entra' { Test-Acces 'admin', 'bloquejat' | Should -BeFalse }
        It 'un convidat no entra'        { Test-Acces 'convidat' | Should -BeFalse }
        It 'un tècnic entra'             { Test-Acces 'tecnic' | Should -BeTrue }
    }
    ```
