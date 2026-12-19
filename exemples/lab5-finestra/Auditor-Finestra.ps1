<#
.SYNOPSIS
    L'auditor del laboratori 1 amb finestra. La feina es fa en un altre fil i la finestra no es congela.
.PARAMETER Captura
    Executa l'auditoria, desa una imatge i tanca (per a les proves).
#>
#Requires -Version 5.1
[CmdletBinding()]
param([string]$Captura, [ValidateSet('System', 'Light', 'Dark')][string]$Tema = 'System')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$finestra = [System.Windows.Markup.XamlReader]::Parse([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Auditor.xaml')))
$ui = @{}
foreach ($nom in 'Equip', 'Executa', 'Desa', 'Progres', 'Llista', 'Peu') { $ui[$nom] = $finestra.FindName($nom) }
if ($finestra.PSObject.Properties['ThemeMode']) { $finestra.ThemeMode = [System.Windows.ThemeMode]::new($Tema) }

$identitat = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$esAdmin = $identitat.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$ui.Equip.Text = "$env:COMPUTERNAME · $(if ($esAdmin) { 'com a administrador' } else { 'com a usuari: algunes comprovacions sortiran com a --' })"

# La llista es pinta des del fil de la finestra; el fil de treball només escriu a la cua.
$files = [System.Collections.ObjectModel.ObservableCollection[object]]::new()
$ui.Llista.ItemsSource = $files
$estat = @{ Feina = $null; Espera = $null; Sortida = $null; Llegits = 0 }
$modul = Join-Path $PSScriptRoot '..\lab1-auditor\Auditor.psm1'

$rellotge = [System.Windows.Threading.DispatcherTimer]@{ Interval = [timespan]::FromMilliseconds(100) }
$rellotge.Add_Tick({
        $acabat = $estat.Espera.IsCompleted        # es mira ABANS de llegir, per no perdre l'últim resultat
        while ($estat.Llegits -lt $estat.Sortida.Count) { $files.Add($estat.Sortida[$estat.Llegits]); $estat.Llegits++ }
        if (-not $acabat) { $ui.Peu.Text = "Comprovant… ($($files.Count))"; return }
        $rellotge.Stop()
        try {
            $estat.Feina.EndInvoke($estat.Espera)
            $mal = @($files | Where-Object { $_.Estat -eq 'MAL' }).Count
            $avis = @($files | Where-Object { $_.Estat -eq 'AVIS' }).Count
            $ui.Peu.Text = "$($files.Count) comprovacions: errors, $mal; avisos, $avis."
        }
        catch { $ui.Peu.Text = "L'auditoria ha fallat: $($_.Exception.Message)" }
        finally {
            $estat.Feina.Dispose(); $estat.Feina = $null
            $ui.Progres.Visibility = 'Hidden'
            $ui.Executa.IsEnabled = $true
            $ui.Desa.IsEnabled = $files.Count -gt 0
        }
    })

$ui.Executa.Add_Click({
        $ui.Executa.IsEnabled = $false             # un segon clic no n'engega una altra
        $ui.Desa.IsEnabled = $false
        $ui.Progres.Visibility = 'Visible'
        $files.Clear()
        $estat.Llegits = 0
        $estat.Sortida = [System.Management.Automation.PSDataCollection[psobject]]::new()
        $entrada = [System.Management.Automation.PSDataCollection[psobject]]::new()
        $entrada.Complete()
        # El camí va com a argument, no enganxat dins del text del guió (L8).
        $estat.Feina = [powershell]::Create().AddScript('param($m) Import-Module $m; Get-AuditoriaWindows').AddArgument($modul)
        $estat.Espera = $estat.Feina.BeginInvoke($entrada, $estat.Sortida)
        $rellotge.Start()
    })

$ui.Desa.Add_Click({
        $dialeg = [Microsoft.Win32.SaveFileDialog]@{ Filter = 'CSV|*.csv'; FileName = "auditoria-$env:COMPUTERNAME.csv" }
        if (-not $dialeg.ShowDialog($finestra)) { return }
        try { $files | Export-Csv -LiteralPath $dialeg.FileName -NoTypeInformation -Encoding UTF8; $ui.Peu.Text = "Desat a $($dialeg.FileName)" }
        catch { $ui.Peu.Text = "No s'ha pogut desar: $($_.Exception.Message)" }
    })

# En tancar, s'atura la feina: si no, el procés quedaria viu en segon pla.
$finestra.Add_Closed({ $rellotge.Stop(); if ($estat.Feina) { $estat.Feina.Stop(); $estat.Feina.Dispose() } })

if ($Captura) {
    . (Join-Path $PSScriptRoot '..\gui\Captura.ps1')
    if ($Tema -eq 'Dark') { $finestra.Tag = 'Fosc' }
    $final = [System.Windows.Threading.DispatcherTimer]@{ Interval = [timespan]::FromMilliseconds(300) }
    $final.Add_Tick({
            if (-not $ui.Executa.IsEnabled) { return }
            $final.Stop(); Save-Finestra -Finestra $finestra -Cami $Captura; $finestra.Close()
        })
    $finestra.Add_ContentRendered({
            $ui.Executa.RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))
            $final.Start()
        })
}
[void]$finestra.ShowDialog()
if ($Captura) { $ui.Peu.Text }
