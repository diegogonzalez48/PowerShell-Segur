# G4 · Finestres que no es congelen

!!! abstract "En 1 minut"
    La finestra té **un sol fil** que dibuixa i atén els clics. Si un botó triga 20 segons, durant 20 segons no es mou res i
    Windows diu «No respon». La feina llarga s'ha de fer **en un altre fil**, i només la finestra toca la finestra.

## El problema

```powershell
$boto.Add_Click({ Start-Sleep 10; $text.Text = 'Fet' })      # 10 segons congelada
```

## La solució, en quatre passes

```text
 fil de la finestra                         fil de treball (runspace)
 ─────────────────                          ─────────────────────────
 clic ► BeginInvoke ──────────────────────► Get-AuditoriaWindows
 rellotge cada 100 ms ◄── cua de resultats ◄── un objecte per comprovació
   └► afegeix files a la llista
 acabat ► EndInvoke ► recull errors, reactiva el botó
```

```powershell
$sortida = [System.Management.Automation.PSDataCollection[psobject]]::new()      # cua segura entre fils
$entrada = [System.Management.Automation.PSDataCollection[psobject]]::new(); $entrada.Complete()
$feina = [powershell]::Create().AddScript('param($m) Import-Module $m; Get-AuditoriaWindows').AddArgument($modul)
$espera = $feina.BeginInvoke($entrada, $sortida)
```

| Peça | Per què |
| --- | --- |
| `[powershell]::Create()` | Un PowerShell nou dins del mateix procés. No veu les teves variables |
| `.AddArgument($modul)` | Les dades viatgen com a argument, no enganxades al text ([L8](../l08-injeccio.md)) |
| `DispatcherTimer` | Un rellotge que s'executa **al fil de la finestra**: pot tocar els controls |
| `EndInvoke` | Aquí surten els errors. Si no el crides, es perden |

!!! warning "Els detalls que fallen a classe"
    - **Desactiva el botó** mentre treballa. Un segon clic n'engegaria una altra.
    - Mira si ha acabat **abans** de llegir la cua. Al revés, es pot perdre l'últim resultat.
    - En **tancar** la finestra, atura la feina. Si no, el procés es queda viu i invisible.
    - Mai `DoEvents()` en un bucle per «descongelar»: deixa entrar clics enmig de la feina.

## I `Start-Job` o `ForEach-Object -Parallel`?

`Start-Job` obre un procés sencer: triga més i els objectes tornen com a còpia. `-Parallel` **espera** que acabin tots, i per
tant també congela. Per a una finestra, un *runspace* com el d'aquí.

## Comprova què has après

??? question "Per què el fil de treball no pot escriure `$ui.Peu.Text = '…'`?"
    Perquè els controls de WPF només els pot tocar el fil que els ha creat. Donaria un error.

??? question "Què veuria l'usuari si no es cridés `EndInvoke`?"
    Si la feina falla, res: la llista quedaria a mitges sense cap missatge.

## Repte

Afegeix un botó «Atura» a l'auditor.

??? success "Solució"
    ```powershell
    $ui.Atura.Add_Click({ if ($estat.Feina) { [void]$estat.Feina.BeginStop($null, $null) } })
    ```
    `BeginStop` no bloqueja la finestra. El rellotge veurà que ha acabat, i `EndInvoke` llançarà l'error que ja es recull.
