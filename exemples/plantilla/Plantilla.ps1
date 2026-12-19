<#
.SYNOPSIS
    Compta les línies d'un o més fitxers. Canvia aquesta feina per la teva.
.DESCRIPTION
    Punt de partida per a guions segurs a PowerShell 7.6 i Windows PowerShell 5.1.
.PARAMETER Cami
    Fitxers per llegir. També s'accepten per la canonada.
.PARAMETER Informe
    Si s'indica, desa el resultat en un CSV (admet -WhatIf).
.EXAMPLE
    .\Plantilla.ps1 -Cami .\dades.txt -Verbose
.EXAMPLE
    Get-ChildItem *.log | .\Plantilla.ps1 -Informe resum.csv -WhatIf
#>
#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
    [Alias('FullName')]
    [ValidateNotNullOrEmpty()]
    [string[]]$Cami,

    [ValidatePattern('\.csv\z')]
    [string]$Informe
)

begin {
    Set-StrictMode -Version Latest          # variables i propietats que no existeixen: error
    $ErrorActionPreference = 'Stop'         # qualsevol error atura el guió
    $resultats = [System.Collections.Generic.List[object]]::new()
}
process {
    foreach ($c in $Cami) {
        try {
            $fitxer = Get-Item -LiteralPath $c          # LiteralPath: els [ ] no són comodins
            Write-Verbose "Llegint $($fitxer.FullName)"
            $linies = 0
            foreach ($linia in [IO.File]::ReadLines($fitxer.FullName)) { $linies++ }
            $resultats.Add([pscustomobject]@{ Fitxer = $fitxer.Name; Linies = $linies })
        }
        catch {
            # Un fitxer que falla no atura els altres, però queda dit.
            Write-Error "No puc llegir '$c': $($_.Exception.Message)" -ErrorAction Continue
        }
    }
}
end {
    if ($Informe -and $PSCmdlet.ShouldProcess($Informe, "Desar l'informe")) {
        $resultats | Export-Csv -LiteralPath $Informe -NoTypeInformation -Encoding UTF8
    }
    $resultats                              # objectes, no text: qui ho crida decideix què en fa
}
