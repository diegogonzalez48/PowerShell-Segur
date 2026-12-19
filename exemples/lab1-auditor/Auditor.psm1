# Auditor.psm1 — semàfor de seguretat bàsic per a Windows Server 2025 i Windows 11. NOMÉS LLEGEIX.
Set-StrictMode -Version Latest

function Get-ValorRegistre([string]$Clau, [string]$Nom) {
    # $null si la clau o el valor no existeixen: «no configurat» és una resposta, no un error.
    $item = Get-Item -LiteralPath $Clau -ErrorAction SilentlyContinue
    if ($item) { $item.GetValue($Nom, $null) }
}

# Cada comprovació és una dada: nom, què es fa i una pista per arreglar-ho.
# El bloc torna «ESTAT|detall». Afegir-ne una de nova és afegir una entrada, sense tocar la resta.
$script:Comprovacions = @(
    @{ Nom = 'Tallafocs'; Pista = 'Set-NetFirewallProfile -All -Enabled True'; Bloc = {
            $apagats = @(Get-NetFirewallProfile -PolicyStore ActiveStore | Where-Object { "$($_.Enabled)" -ne 'True' })
            if ($apagats) { "MAL|desactivat a: $($apagats.Name -join ', ')" } else { 'OK|els tres perfils actius' } }
    }
    @{ Nom = 'Antivirus en temps real'; Pista = 'Set-MpPreference -DisableRealtimeMonitoring $false'; Bloc = {
            $d = Get-MpComputerStatus
            if ($d.RealTimeProtectionEnabled) { "OK|signatures de fa $($d.AntivirusSignatureAge) dies" } else { 'MAL|Defender no protegeix en temps real' } }
    }
    @{ Nom = 'SMB 1'; Pista = 'Set-SmbServerConfiguration -EnableSMB1Protocol $false'; Bloc = {
            if ((Get-SmbServerConfiguration).EnableSMB1Protocol) { 'MAL|activat' } else { 'OK|desactivat' } }
    }
    @{ Nom = 'Signatura SMB obligatòria'; Pista = 'Set-SmbServerConfiguration -RequireSecuritySignature $true'; Bloc = {
            if ((Get-SmbServerConfiguration).RequireSecuritySignature) { 'OK|sí' } else { 'AVIS|el servidor accepta connexions sense signar' } }
    }
    @{ Nom = 'LLMNR'; Pista = 'GPO: Desactivar la resolució de noms de multidifusió'; Bloc = {
            if ((Get-ValorRegistre 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' 'EnableMulticast') -eq 0) { 'OK|desactivat per política' }
            else { 'AVIS|actiu: permet robar credencials a la xarxa local' } }
    }
    @{ Nom = 'Escriptori remot (NLA)'; Pista = 'Exigir autenticació a nivell de xarxa'; Bloc = {
            $ts = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server'
            if ((Get-ValorRegistre $ts 'fDenyTSConnections') -ne 0) { 'OK|escriptori remot tancat' }
            elseif ((Get-ValorRegistre "$ts\WinStations\RDP-Tcp" 'UserAuthentication') -eq 1) { 'OK|obert amb NLA' }
            else { 'MAL|obert sense NLA' } }
    }
    @{ Nom = 'Compte de convidat'; Pista = 'Disable-LocalUser'; Bloc = {
            # El SID acabat en -501 és sempre el convidat, es digui com es digui i en qualsevol idioma.
            $g = Get-LocalUser | Where-Object { $_.SID.Value -like '*-501' }
            if ($g -and $g.Enabled) { "MAL|actiu: $($g.Name)" } else { 'OK|desactivat' } }
    }
    @{ Nom = 'Administradors locals'; Pista = 'Treure els comptes que no calguin'; Bloc = {
            $n = @(Get-LocalGroupMember -SID 'S-1-5-32-544').Count
            if ($n -le 3) { "OK|membres: $n" } else { "AVIS|membres: $n" } }
    }
    @{ Nom = 'Control de comptes (UAC)'; Pista = 'EnableLUA = 1'; Bloc = {
            if ((Get-ValorRegistre 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' 'EnableLUA') -eq 1) { 'OK|activat' } else { 'MAL|desactivat' } }
    }
    @{ Nom = 'Registre de PowerShell'; Pista = 'GPO: Activar el registre de blocs de scripts'; Bloc = {
            if ((Get-ValorRegistre 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging' 'EnableScriptBlockLogging') -eq 1) { 'OK|blocs de codi registrats' }
            else { 'AVIS|no es registra el codi que s''executa' } }
    }
    @{ Nom = 'Actualitzacions'; Pista = 'Windows Update'; Bloc = {
            $u = Get-CimInstance Win32_QuickFixEngineering | Where-Object InstalledOn | Sort-Object InstalledOn | Select-Object -Last 1
            if (-not $u) { '--|no en trobo la data' }
            else {
                $dies = [int]((Get-Date) - $u.InstalledOn).TotalDays
                if ($dies -le 45) { "OK|l'última, fa $dies dies" } else { "AVIS|l'última, fa $dies dies" }
            } }
    }
)

function Get-AuditoriaWindows {
    <#
    .SYNOPSIS
        Torna un objecte per comprovació, amb Estat (OK, AVIS, MAL o --), Comprovacio, Detall i Pista.
    .DESCRIPTION
        «--» vol dir que no s'ha pogut comprovar (per exemple, per falta de permisos). No és un OK.
    .PARAMETER Nom
        Només les comprovacions que coincideixin amb aquest patró.
    .EXAMPLE
        Get-AuditoriaWindows | Where-Object Estat -eq 'MAL'
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([string]$Nom = '*')

    foreach ($c in $script:Comprovacions | Where-Object { $_.Nom -like $Nom }) {
        Write-Verbose "Comprovant: $($c.Nom)"
        try {
            $ErrorActionPreference = 'Stop'
            $estat, $detall = (& $c.Bloc) -split '\|', 2
        }
        catch { $estat = '--'; $detall = ($_.Exception.Message -split "`r?`n")[0] }
        [pscustomobject]@{ Estat = $estat; Comprovacio = $c.Nom; Detall = $detall; Pista = $c.Pista }
    }
}

Export-ModuleMember -Function Get-AuditoriaWindows
