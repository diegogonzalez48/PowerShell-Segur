# G3 · WPF modern amb Fluent

!!! abstract "En 1 minut"
    A WPF, el **disseny** va en un fitxer XAML i el **codi**, a part. No es col·loquen píxels: es diu «això va sota d'allò» i la
    finestra s'adapta. Amb PowerShell 7.6, una sola línia li dona l'aspecte de Windows 11, amb mode clar i fosc.

![Verificador de fitxers amb el tema Fluent](../captures/wpf-ps7.png)

## El disseny: XAML

```xml title="exemples/gui/Verificador.xaml"
--8<-- "exemples/gui/Verificador.xaml"
```

| Contenidor | Com col·loca |
| --- | --- |
| `StackPanel` | Un element sota de l'altre (o al costat) |
| `DockPanel` | Enganxats a les vores, i l'últim omple la resta |
| `Grid` | Files i columnes: `Auto` (el que ocupi), `*` (el que sobri) |

Els elements que el codi ha de tocar porten `x:Name`. Si copies XAML de Visual Studio, treu-ne l'atribut `x:Class` i els
esdeveniments (`Click="…"`): només funcionen amb C#.

## El codi

```powershell title="exemples/gui/Verificador.ps1"
--8<-- "exemples/gui/Verificador.ps1"
```

Les quatre passes, sempre iguals: **carregar** el XAML, **trobar** els controls amb `FindName`, **connectar** els
esdeveniments i **mostrar** la finestra.

## La línia que la fa moderna

```powershell
$finestra.ThemeMode = [System.Windows.ThemeMode]::new('System')   # o Light, Dark
```

`System` segueix el que hagi triat l'usuari a Windows. Microsoft encara marca aquesta propietat com a **experimental**: podria
canviar. Per això el guió comprova primer si existeix, i sense ella funciona igual amb l'aspecte clàssic.

No fixis colors de fons ni de text: són el que canvia amb el tema. Els de l'exemple (verd, vermell) s'han triat perquè es
llegeixin sobre clar i sobre fosc.

## Errors típics

| Missatge o símptoma | Causa | Solució |
| --- | --- | --- |
| `Unable to find type [System.Windows.Window]` | Falta carregar WPF | `Add-Type -AssemblyName PresentationFramework` |
| `The calling thread must be STA` | Consola amb `-MTA` | `pwsh -STA` (és el normal) |
| `Specified class name … doesn't match` | Ha quedat `x:Class` | Treure'l |
| Un clic no fa res i no diu per què | Error dins de l'esdeveniment | `try/catch` que ho ensenyi en pantalla |
| `FindName` torna buit | El nom no coincideix o és dins d'una plantilla | Revisar `x:Name` |

## Comprova què has après

??? question "Què has de canviar per passar de mode clar a fosc?"
    Res del XAML: `ThemeMode`. Si haguessis fixat els colors, sí.

??? question "Per què el botó «Comprova» comença desactivat?"
    Perquè encara no hi ha un fitxer ni 64 xifres hexadecimals. És una ajuda a l'usuari; la comprovació de debò és al codi.

## Repte

Accepta que s'arrossegui un fitxer sobre la finestra.

??? success "Solució"
    ```powershell
    $finestra.AllowDrop = $true
    $finestra.Add_Drop({
        $f = $args[1].Data.GetData([System.Windows.DataFormats]::FileDrop)
        if ($f) { $ui.Fitxer.Text = $f[0]; Test-Formulari }
    })
    ```
