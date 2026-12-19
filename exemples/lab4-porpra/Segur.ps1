<#
.SYNOPSIS
    Solució del laboratori 4: el mateix gestor de tiquets, sense els forats.
.EXAMPLE
    .\Segur.ps1 -Nou t1 -Prioritat 3 -Text 'no va la impressora'
.EXAMPLE
    .\Segur.ps1 -Cerca impressora
.EXAMPLE
    .\Segur.ps1 -NetejaDies 30 -WhatIf
#>
#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    # Llista d'acceptats: sense «\», «/», «..» ni «:». \z i no $, que deixaria passar un salt de línia final.
    [Parameter(Mandatory, ParameterSetName = 'Nou')][ValidatePattern('^[A-Za-z0-9][A-Za-z0-9_-]{0,63}\z')][string]$Nou,
    [Parameter(Mandatory, ParameterSetName = 'Nou')][ValidateRange(1, 5)][int]$Prioritat,
    [Parameter(Mandatory, ParameterSetName = 'Nou')][ValidateLength(1, 500)][string]$Text,
    [Parameter(Mandatory, ParameterSetName = 'Cerca')][ValidateNotNullOrEmpty()][string]$Cerca,
    [Parameter(Mandatory, ParameterSetName = 'Neteja')][ValidateRange(1, 3650)][int]$NetejaDies,
    [string]$Carpeta = (Join-Path (Get-Location).ProviderPath 'tiquets')
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

switch ($PSCmdlet.ParameterSetName) {
    'Nou' {
        [void](New-Item -ItemType Directory -Path $Carpeta -Force)
        $cami = Join-Path $Carpeta "$Nou.txt"
        $tiquet = [ordered]@{ prioritat = $Prioritat; text = $Text } | ConvertTo-Json -Compress
        if ($PSCmdlet.ShouldProcess($cami, 'Crear el tiquet')) {
            # CreateNew falla si ja existeix: comprovar i crear és una sola operació.
            try { $flux = [IO.File]::Open($cami, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write) }
            catch [IO.IOException] { throw "El tiquet $Nou ja existeix" }
            try { $bytes = [Text.Encoding]::UTF8.GetBytes($tiquet); $flux.Write($bytes, 0, $bytes.Length) }
            finally { $flux.Dispose() }
            "Tiquet $Nou creat"
        }
    }
    'Cerca' {
        # SimpleMatch: text literal. El que escriu l'usuari només és una dada.
        Get-ChildItem -LiteralPath $Carpeta -Filter *.txt -File |
            Where-Object { (Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).text.IndexOf($Cerca, [StringComparison]::OrdinalIgnoreCase) -ge 0 } |
            Select-Object -ExpandProperty Name
    }
    'Neteja' {
        # Sense clau al codi: qui pot esborrar ho decideixen els permisos de la carpeta.
        $limit = (Get-Date).AddDays(-$NetejaDies)
        Get-ChildItem -LiteralPath $Carpeta -Filter *.txt -File | Where-Object LastWriteTime -lt $limit |
            ForEach-Object { if ($PSCmdlet.ShouldProcess($_.Name, 'Esborrar')) { Remove-Item -LiteralPath $_.FullName -Confirm:$false; $_.Name } }
    }
}
