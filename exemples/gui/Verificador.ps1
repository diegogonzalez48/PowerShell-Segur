<#
.SYNOPSIS
    WPF: comprova el SHA-256 d'un fitxer. Tema Fluent a PowerShell 7; aspecte clàssic al 5.1.
.PARAMETER Captura
    Desa una imatge de la finestra i la tanca (per a les proves).
#>
#Requires -Version 5.1
[CmdletBinding()]
param([string]$Captura, [string]$Fitxer, [string]$Suma, [ValidateSet('System', 'Light', 'Dark')][string]$Tema = 'System')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# El XAML és codi: es llegeix d'un fitxer al costat del guió, mai d'una font externa.
$text = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Verificador.xaml'))
$finestra = [System.Windows.Markup.XamlReader]::Parse($text)
$ui = @{}
foreach ($nom in 'Fitxer', 'Tria', 'Suma', 'Comprova', 'Resultat') { $ui[$nom] = $finestra.FindName($nom) }

# ThemeMode existeix des de .NET 9. Si no hi és (5.1), la finestra funciona igual.
if ($finestra.PSObject.Properties['ThemeMode']) { $finestra.ThemeMode = [System.Windows.ThemeMode]::new($Tema) }

function Test-Formulari {
    $ui.Comprova.IsEnabled = $ui.Fitxer.Text -ne '' -and $ui.Suma.Text.Trim() -match '^[0-9a-fA-F]{64}\z'
}
function Show-Resultat([string]$Missatge, [string]$Color) {
    $ui.Resultat.Text = $Missatge
    $ui.Resultat.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Color)
}

$ui.Tria.Add_Click({
        $dialeg = [Microsoft.Win32.OpenFileDialog]::new()
        if ($dialeg.ShowDialog($finestra)) { $ui.Fitxer.Text = $dialeg.FileName; Test-Formulari }
    })
$ui.Suma.Add_TextChanged({ $ui.Resultat.Text = ''; Test-Formulari })
$ui.Comprova.Add_Click({
        # Sense aquest try, un error dins d'un clic es perd o tanca la finestra.
        try {
            $real = (Get-FileHash -LiteralPath $ui.Fitxer.Text -Algorithm SHA256).Hash
            if ($real -eq $ui.Suma.Text.Trim()) { Show-Resultat '✔ Coincideix: el fitxer és el publicat.' '#1E9E5A' }
            else { Show-Resultat '✖ NO coincideix. No obris aquest fitxer.' '#E5484D' }
        }
        catch { Show-Resultat "No s'ha pogut llegir: $($_.Exception.Message)" '#E5484D' }
    })

if ($Fitxer) { $ui.Fitxer.Text = $Fitxer }
if ($Suma) { $ui.Suma.Text = $Suma }
Test-Formulari

if ($Captura) {
    . (Join-Path $PSScriptRoot 'Captura.ps1')
    if ($Tema -eq 'Dark') { $finestra.Tag = 'Fosc' }
    $finestra.Add_ContentRendered({
            $ui.Comprova.RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))
            $finestra.Dispatcher.Invoke([action] {}, [System.Windows.Threading.DispatcherPriority]::ApplicationIdle)
            Save-Finestra -Finestra $finestra -Cami $Captura
            $finestra.Close()
        })
}
[void]$finestra.ShowDialog()
if ($Captura) { $ui.Resultat.Text }
