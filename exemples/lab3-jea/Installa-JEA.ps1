<#
.SYNOPSIS
    Instal·la (o treu, amb -Desfes) el punt de connexió JEA «Suport». Cal Windows PowerShell 5.1 com a administrador.
.PARAMETER Grup
    Grup que hi podrà entrar. En un domini: 'EMPRESA\GG_Suport'.
#>
#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [ValidatePattern('^[^\\]+\\[^\\]+\z')][string]$Grup = 'BUILTIN\Remote Management Users',
    [switch]$Desfes
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$desti = Join-Path $env:ProgramFiles 'WindowsPowerShell\Modules\AsixJEA'

if ($Desfes) {
    if ($PSCmdlet.ShouldProcess('Suport', 'Treure el punt de connexió JEA')) {
        Unregister-PSSessionConfiguration -Name Suport -Force
        Remove-Item -LiteralPath $desti -Recurse -Force
    }
    return
}

$pssc = Join-Path ([IO.Path]::GetTempPath()) "Suport-$([guid]::NewGuid()).pssc"
try {
    New-PSSessionConfigurationFile -Path $pssc -SessionType RestrictedRemoteServer -RunAsVirtualAccount `
        -TranscriptDirectory 'C:\ProgramData\JEA\Transcripcions' -RoleDefinitions @{ $Grup = @{ RoleCapabilities = 'Suport' } }
    if (-not (Test-PSSessionConfigurationFile -Path $pssc)) { throw 'El fitxer de sessió no és vàlid' }
    if ($PSCmdlet.ShouldProcess("Suport per a $Grup", 'Registrar el punt de connexió JEA (reinicia WinRM)')) {
        # A Program Files només hi escriu un administrador: si un usuari pogués canviar el rol, JEA no serviria.
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'AsixJEA') -Destination (Split-Path $desti) -Recurse -Force
        [void](New-Item -ItemType Directory -Force -Path 'C:\ProgramData\JEA\Transcripcions')
        [void](Register-PSSessionConfiguration -Name Suport -Path $pssc -Force)
    }
}
finally { Remove-Item -LiteralPath $pssc -ErrorAction SilentlyContinue }
