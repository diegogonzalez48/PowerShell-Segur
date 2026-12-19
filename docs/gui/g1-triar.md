# G1 · Quina interfície triar?

!!! abstract "En 1 minut"
    Una finestra serveix perquè una altra persona faci servir la teva eina **sense saber PowerShell**. Si només la fas servir
    tu, una bona funció amb paràmetres és millor. Quan sí que cal, el curs recomana **WPF amb el tema Fluent**; Windows Forms,
    per a coses petites o per mantenir el que ja existeix.

## El mateix programa, dues èpoques

Les dues captures surten del **mateix fitxer XAML**. Només canvia la versió de PowerShell que l'obre:

=== "PowerShell 7.6 (Fluent)"

    ![Finestra amb aspecte de Windows 11: camps arrodonits, resultat en verd](../captures/wpf-ps7.png)

=== "7.6 en mode fosc"

    ![La mateixa finestra en fosc, amb el resultat en vermell](../captures/wpf-fosc-ps7.png)

=== "Windows PowerShell 5.1"

    ![La mateixa finestra amb l'aspecte clàssic de WPF](../captures/wpf-ps5.png)

## Comparació

| Opció | Aspecte | Dificultat | Quan |
| --- | --- | --- | --- |
| **Paràmetres i `Get-Help`** | Consola | Cap | Eines per a tècnics. També es pot automatitzar |
| **`Out-GridView`** | Taula amb filtre | Una línia | Triar un element: `Get-Service | Out-GridView -PassThru` |
| **Consola interactiva** (`Out-ConsoleGridView`) | Text amb menús | Baixa | Servidors sense escriptori (Server Core) i SSH |
| **Windows Forms** | Clàssic | Baixa | Un formulari petit; eines heretades |
| **WPF + Fluent** | Windows 11 | Mitjana | Eines noves per a altres persones |
| **Web** (per exemple, Windows Admin Center) | Navegador | Alta | Molts usuaris o molts servidors |
| **WinUI 3** | El més nou | Alta | Aplicacions en C#. Des de PowerShell no és pràctic |

## La regla d'or: primer el mòdul, després la finestra

```text
 Auditor.psm1  ──►  consola:  Get-AuditoriaWindows | Export-Csv …
 (la feina)    ──►  finestra: Auditor-Finestra.ps1
               ──►  proves:   Curs.Tests.ps1
```

La finestra només **demana dades i ensenya resultats**. La feina és en un mòdul que es pot provar i automatitzar sense obrir
res. Si poses la lògica dins dels botons, cada canvi s'ha de provar clicant.

!!! danger "🔒 Seguretat: una finestra no és un control"
    Desactivar un botó no impedeix fer l'acció: qui pot obrir el guió pot cridar la funció directament. Els permisos s'han de
    comprovar on es fa la feina: al servidor, a l'AD o amb [JEA](../labs/lab3-jea.md).

## Comprova què has après

??? question "Has de donar una eina a secretaria per veure si un fitxer és l'oficial. Què tries?"
    WPF: no fan servir la consola, i és una eina nova.

??? question "I per reiniciar serveis en 40 servidors cada nit?"
    Cap finestra: una funció i una tasca programada.
