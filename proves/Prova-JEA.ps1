# Prova-JEA.ps1 — instal·la el punt JEA en una màquina d'un sol ús (CI o VM amb instantània), hi entra amb un
# usuari sense privilegis i comprova què pot fer i què no. NO l'executis en un servidor de veritat.
#Requires -Version 5.1
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
if (-not $env:CI) { throw 'Només en una màquina d''un sol ús: defineix $env:CI = 1 si n''estàs segur.' }

Enable-PSRemoting -SkipNetworkProfileCheck -Force | Out-Null
$clau = [Convert]::ToBase64String([guid]::NewGuid().ToByteArray()) + 'aA1!'
$segura = New-Object Security.SecureString
$clau.ToCharArray() | ForEach-Object { $segura.AppendChar($_) }
New-LocalUser -Name suport-curs -Password $segura | Out-Null
Add-LocalGroupMember -SID 'S-1-5-32-580' -Member suport-curs
& (Join-Path $PSScriptRoot '..\exemples\lab3-jea\Installa-JEA.ps1') -Confirm:$false
Start-Sleep 5

$cred = New-Object pscredential "$env:COMPUTERNAME\suport-curs", $segura
$s = New-PSSession -ComputerName localhost -ConfigurationName Suport -Credential $cred
$fallades = 0
function Test-Cas([string]$Nom, [bool]$HaDePoder, [scriptblock]$Bloc) {
    $error_ = ''
    try { Invoke-Command -Session $s -ScriptBlock $Bloc -ErrorAction Stop | Out-Null; $pot = $true } catch { $pot = $false; $error_ = $_.Exception.Message }
    if ($pot -eq $HaDePoder) { Write-Host "ok     $Nom $(if ($error_) { "→ $error_" })" } else { Write-Host "FALLA  $Nom $error_"; $script:fallades++ }
}
Write-Host (Invoke-Command -Session $s { Get-Command } | Select-Object -ExpandProperty Name | Out-String)
Test-Cas 'pot veure serveis' $true { Get-Service -Name EventLog }
Test-Cas 'pot reiniciar la cua d''impressió' $true { Restart-Service -Name Spooler }
Test-Cas 'NO pot reiniciar un altre servei' $false { Restart-Service -Name EventLog }
Test-Cas 'NO pot llegir fitxers' $false { Get-Content C:\Windows\win.ini }
Test-Cas 'NO pot crear usuaris' $false { net user pirata /add }
Test-Cas 'NO pot fer servir .NET' $false { [IO.File]::Exists('C:\') }
Remove-PSSession $s
Write-Host "Transcripcions: $(@(Get-ChildItem C:\ProgramData\JEA\Transcripcions -Recurse -File).Count)"
exit $fallades
