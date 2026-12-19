<#
.SYNOPSIS
    Windows Forms: llista de serveis amb cercador. Només llegeix.
.PARAMETER Captura
    Desa una imatge de la finestra i la tanca (per a les proves).
#>
#Requires -Version 5.1
[CmdletBinding()]
param([string]$Captura, [switch]$Fosc)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
if ($Fosc -and $PSVersionTable.PSVersion.Major -ge 7) {
    [System.Windows.Forms.Application]::SetColorMode([System.Windows.Forms.SystemColorMode]::Dark)
}

$finestra = [System.Windows.Forms.Form]@{
    Text = 'Serveis'; ClientSize = '620, 400'; StartPosition = 'CenterScreen'; MinimumSize = '420, 300'
    Font = [System.Drawing.Font]::new('Segoe UI', 10)
}
$etiqueta = [System.Windows.Forms.Label]@{ Text = '&Cerca:'; Location = '12, 15'; AutoSize = $true }
$cerca = [System.Windows.Forms.TextBox]@{ Location = '75, 12'; Width = 533; Anchor = 'Top, Left, Right'; MaxLength = 60 }
$llista = [System.Windows.Forms.ListView]@{
    Location = '12, 48'; Size = '596, 310'; Anchor = 'Top, Bottom, Left, Right'
    View = 'Details'; FullRowSelect = $true; GridLines = $true
}
[void]$llista.Columns.Add('Nom', 190)
[void]$llista.Columns.Add('Descripció', 290)
[void]$llista.Columns.Add('Estat', 90)
$peu = [System.Windows.Forms.Label]@{ Location = '12, 370'; AutoSize = $true; Anchor = 'Bottom, Left' }
$finestra.Controls.AddRange(@($etiqueta, $cerca, $llista, $peu))

$serveis = Get-Service -ErrorAction SilentlyContinue | Sort-Object Name

function Update-Llista {
    # IndexOf i no -like ni -match: el que s'escriu al quadre és text, no un patró.
    $trobats = @($serveis | Where-Object { $_.Name.IndexOf($cerca.Text, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
    $llista.BeginUpdate()
    $llista.Items.Clear()
    foreach ($s in $trobats) {
        $fila = [System.Windows.Forms.ListViewItem]::new([string[]]($s.Name, $s.DisplayName, "$($s.Status)"))
        [void]$llista.Items.Add($fila)
    }
    $llista.EndUpdate()
    $peu.Text = "$($trobats.Count) de $($serveis.Count) serveis"
}

$cerca.Add_TextChanged({ Update-Llista })
Update-Llista

if ($Captura) {
    $cerca.Text = 'win'
    $finestra.Show()
    $finestra.Refresh()
    [System.Windows.Forms.Application]::DoEvents()
    $imatge = [System.Drawing.Bitmap]::new($finestra.Width, $finestra.Height)
    $finestra.DrawToBitmap($imatge, [System.Drawing.Rectangle]::new(0, 0, $finestra.Width, $finestra.Height))
    $imatge.Save($Captura, [System.Drawing.Imaging.ImageFormat]::Png)
    $imatge.Dispose()
    $peu.Text
}
else { [void]$finestra.ShowDialog() }
$finestra.Dispose()
