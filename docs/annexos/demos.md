# D · Les demos a classe

## Executar-les en directe

```powershell
cd PowerShell-Segur\exemples\demos
.\demo.ps1 -Llista
.\demo.ps1 l08            # pas a pas: una tecla escriu l'ordre, una altra l'executa
.\demo.ps1 -Auto l08      # va sola, amb pauses
```

Prova-les amb `pwsh` i amb `powershell`: algunes sortides canvien a propòsit. Cada demo treballa en una carpeta temporal que
s'esborra en acabar. La L12 necessita PSScriptAnalyzer.

## Com s'escriu una demo

```text
# Text que s'explica en pantalla
$ ordre que s'executa
> continuació de l'ordre
? text que ha de sortir
?7: text que només ha de sortir a PowerShell 7
?5: text que només ha de sortir a Windows PowerShell 5.1
```

```powershell
.\demo.ps1 -Prova          # comprova que totes continuen sent certes
```

El workflow `proves.yml` ho fa a Windows Server 2025, amb les dues versions, a cada canvi i l'1 de cada mes.

## Tornar a gravar

A GitHub: **Actions → Torna a gravar → Run workflow**. Deixa les gravacions i les captures de les finestres a la branca
`gravacions`; obre'n una pull request cap a `main`. O al teu equip:

```powershell
.\demo.ps1 -Grava ..\..\docs\demos
```

!!! info "Què és real i què no"
    Les ordres i els resultats són reals, de Windows Server 2025. El ritme amb què s'escriuen i les pauses els posa el motor, i
    la ruta `C:\lab` de l'indicador és fixa per fer-la curta.

## El motor

```powershell title="exemples/demos/demo.ps1"
--8<-- "exemples/demos/demo.ps1"
```
