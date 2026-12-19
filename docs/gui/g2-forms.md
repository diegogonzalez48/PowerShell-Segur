# G2 · Windows Forms

!!! abstract "En 1 minut"
    Windows Forms és de 2002 i continua viu. Es creen els controls des del codi, es col·loquen per coordenades i es diu què ha de
    passar quan algú fa alguna cosa: això és un **esdeveniment**. En 60 línies tens una eina útil.

## El resultat

=== "Clar"

    ![Llista de serveis amb cercador, tema clar](../captures/forms-ps7.png)

=== "Fosc (PowerShell 7.6)"

    ![La mateixa llista en mode fosc](../captures/forms-fosc-ps7.png)

## El mínim

```powershell
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$finestra = [System.Windows.Forms.Form]@{ Text = 'Hola'; ClientSize = '300, 120'; StartPosition = 'CenterScreen' }
$boto = [System.Windows.Forms.Button]@{ Text = '&Saluda'; Location = '100, 45' }
$boto.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Hola, $env:USERNAME") })
$finestra.Controls.Add($boto)
[void]$finestra.ShowDialog()
$finestra.Dispose()
```

| Peça | Què és |
| --- | --- |
| `[Form]@{ … }` | Crea l'objecte i n'omple les propietats d'un cop |
| `Location`, `Size` | Posició i mida, en píxels |
| `Anchor` | A quines vores s'enganxa quan la finestra canvia de mida |
| `Add_Click({ … })` | Què fer quan es clica |
| `&Saluda` | ++alt+s++ també el prem |

## El guió sencer

```powershell title="exemples/gui/Serveis-Forms.ps1"
--8<-- "exemples/gui/Serveis-Forms.ps1"
```

```powershell
cd PowerShell-Segur\exemples\gui
.\Serveis-Forms.ps1            # o amb -Fosc a PowerShell 7
```

Fixa't que el cercador fa servir `IndexOf` i no `-match`: si algú escriu `[`, amb `-match` la finestra petaria amb un error
d'expressió regular.

## Per què no és la recomanada

- **Coordenades fixes**: amb un text més llarg o una altra escala de pantalla, les coses se solapen.
- **Disseny i codi barrejats**: canviar un color vol dir tocar el programa.
- **Mode fosc parcial**: mira la captura: la barra de títol i algunes vores no hi acaben d'anar.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| La finestra surt darrere de tot | La consola té el focus | `$finestra.TopMost = $true` un moment, o `Add_Shown({ $this.Activate() })` |
| Una variable no canvia des d'un clic | L'esdeveniment té el seu àmbit | Modifica un objecte (`$estat.Valor = …`) o `$script:` |
| Textos borrosos | Escala de pantalla | WPF no té aquest problema |

## Repte

Afegeix al guió un botó que copiï al porta-retalls el nom dels serveis que es veuen.

??? success "Solució"
    ```powershell
    $copia = [System.Windows.Forms.Button]@{ Text = 'Co&pia'; Location = '533, 364'; Anchor = 'Bottom, Right' }
    $copia.Add_Click({ if ($llista.Items.Count) { Set-Clipboard ($llista.Items | ForEach-Object Text) } })
    $finestra.Controls.Add($copia)
    ```
