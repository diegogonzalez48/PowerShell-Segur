#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0' }
# Proves dels exemples. Ús: Invoke-Pester proves
BeforeAll {
    $ex = Join-Path $PSScriptRoot '..\exemples'
    $motor = (Get-Process -Id $PID).Path
    function Invoke-Guio([string]$Guio) { & $motor -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File (Join-Path $ex $Guio) @args 2>&1 | Out-String }
}

Describe 'Plantilla' {
    BeforeAll { $p = Join-Path $ex 'plantilla\Plantilla.ps1'; Set-Content -LiteralPath "$TestDrive\dades [1].txt" 'a', 'b' }
    It 'compta línies d''un nom amb claudàtors' { (& $p -Cami "$TestDrive\dades [1].txt").Linies | Should -Be 2 }
    It 'accepta fitxers per la canonada' { (Get-ChildItem $TestDrive -Filter *.txt | & $p).Fitxer | Should -Be 'dades [1].txt' }
    It 'diu quin fitxer falla i continua' {
        $r = & $p -Cami 'C:\no-existeix', "$TestDrive\dades [1].txt" -ErrorVariable e -ErrorAction SilentlyContinue 2>$null
        @($r).Count | Should -Be 1
    }
    It '-WhatIf no escriu' { & $p -Cami "$TestDrive\dades [1].txt" -Informe "$TestDrive\r.csv" -WhatIf | Out-Null; "$TestDrive\r.csv" | Should -Not -Exist }
}

Describe 'Lab 1 · auditor' {
    BeforeAll { Import-Module (Join-Path $ex 'lab1-auditor\Auditor.psm1') -Force }
    It 'torna onze comprovacions amb un estat vàlid' {
        $r = Get-AuditoriaWindows
        $r.Count | Should -Be 11
        $r.Estat | ForEach-Object { $_ | Should -BeIn 'OK', 'AVIS', 'MAL', '--' }
    }
    It 'MAL si un perfil del tallafocs és apagat' {
        Mock -ModuleName Auditor Get-NetFirewallProfile { [pscustomobject]@{ Name = 'Public'; Enabled = 'False' } }
        (Get-AuditoriaWindows -Nom Tallafocs).Estat | Should -Be 'MAL'
    }
    It 'un error no és un OK' {
        Mock -ModuleName Auditor Get-NetFirewallProfile { throw 'Accés denegat' }
        (Get-AuditoriaWindows -Nom Tallafocs).Estat | Should -Be '--'
    }
}

Describe 'Lab 2 · detecció' {
    BeforeAll {
        Import-Module (Join-Path $ex 'lab2-deteccio\Acces.psm1') -Force
        $r = Import-Csv (Join-Path $ex 'lab2-deteccio\accessos-exemple.csv') -Delimiter ';' | Find-AccesSospitos
    }
    It 'troba tres adreces' { $r.Count | Should -Be 3 }
    It 'força bruta' { ($r | Where-Object Ip -eq '203.0.113.50').Gravetat | Should -Be 'SOSPITA' }
    It 'polvorització' { ($r | Where-Object Ip -eq '198.51.100.23').Gravetat | Should -Be 'POLVORITZACIO' }
    It 'entrada després de les fallades' { ($r | Where-Object Gravetat -eq 'CRITIC').HaEntrat | Should -Be 'joan.serra' }
    It 'no acusa qui s''equivoca un cop' { $r.Ip | Should -Not -Contain '192.168.150.21' }
    It 'llegeix un esdeveniment real pel nom dels camps' {
        $xml = '<Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event"><System><EventID>4625</EventID><TimeCreated SystemTime="2026-12-19T08:00:00.0000000Z"/></System><EventData><Data Name="TargetUserName">x IpAddress 10.0.0.1</Data><Data Name="LogonType">3</Data><Data Name="IpAddress">198.51.100.23</Data></EventData></Event>'
        $a = $xml | ConvertFrom-EsdevenimentAcces
        $a.Ip | Should -Be '198.51.100.23'
        $a.Id | Should -Be 4625
    }
    It 'detecta un accés fallit de debò' -Skip:(-not $env:CI) {
        auditpol /set /subcategory:"{0CCE9215-69AE-11D9-BED3-505054503030}" /failure:enable | Out-Null
        1..6 | ForEach-Object { cmd /c 'net use \\127.0.0.1\IPC$ /user:ningu-curs clau-dolenta >nul 2>&1' }
        $global:LASTEXITCODE = 0
        Start-Sleep 3
        (Get-Acces -Hores 1 | Where-Object { $_.Id -eq 4625 -and $_.Usuari -eq 'ningu-curs' } | Measure-Object).Count | Should -BeGreaterOrEqual 1
    }
}

Describe 'Lab 3 · JEA' {
    It 'el fitxer de sessió és vàlid' { Test-PSSessionConfigurationFile (Join-Path $ex 'lab3-jea\Suport.pssc') | Should -BeTrue }
    It 'el mòdul té un manifest vàlid' { (Test-ModuleManifest (Join-Path $ex 'lab3-jea\AsixJEA\AsixJEA.psd1')).Version | Should -Be '1.0.0' }
}

Describe 'Lab 4 · porpra' {
    BeforeEach { $t = Join-Path $TestDrive ([guid]::NewGuid()); New-Item -ItemType Directory $t | Out-Null; Push-Location $t }
    AfterEach { Pop-Location }
    It 'vulnerable: ús normal' { Invoke-Guio 'lab4-porpra\Vulnerable.ps1' nou t1 3 hola | Should -Match 'Tiquet t1 creat' }
    It 'vulnerable: Invoke-Expression explotable' {
        [void](New-Item -ItemType Directory tiquets); Set-Content tiquets\a.txt x
        [void](Invoke-Guio 'lab4-porpra\Vulnerable.ps1' cerca "x*' }; New-Item PIRATA1; { '")
        'PIRATA1' | Should -Exist
    }
    It 'vulnerable: cmd explotable' { [void](Invoke-Guio 'lab4-porpra\Vulnerable.ps1' nou 'a&mkdir PIRATA2&rem' 3 hola); 'PIRATA2' | Should -Exist }
    It 'vulnerable: surt de la carpeta' { [void](Invoke-Guio 'lab4-porpra\Vulnerable.ps1' nou '..\fora' 3 hola); 'fora.txt' | Should -Exist }
    It 'segur: crea, cerca i no sobreescriu' {
        $s = Join-Path $ex 'lab4-porpra\Segur.ps1'
        & $s -Nou t1 -Prioritat 3 -Text "l'àvia diu hola" -Confirm:$false | Should -Match creat
        & $s -Cerca 'ÀVIA' | Should -Be 't1.txt'
        { & $s -Nou t1 -Prioritat 3 -Text x -Confirm:$false } | Should -Throw '*ja existeix*'
    }
    It 'segur: rebutja <nom>' -ForEach @(@{ nom = '..\fora' }, @{ nom = 'a&echo.>PIRATA&rem' }, @{ nom = "t1`n" }, @{ nom = 'C:\x' }) {
        { & (Join-Path $ex 'lab4-porpra\Segur.ps1') -Nou $nom -Prioritat 3 -Text x -Confirm:$false } | Should -Throw
    }
    It 'segur: cerca hostil sense efecte' {
        $s = Join-Path $ex 'lab4-porpra\Segur.ps1'
        & $s -Nou t1 -Prioritat 1 -Text hola -Confirm:$false | Out-Null
        & $s -Cerca "x*' }; New-Item PIRATA1; { '" | Should -BeNullOrEmpty
        'PIRATA1' | Should -Not -Exist
    }
    It 'segur: -WhatIf no esborra' {
        $s = Join-Path $ex 'lab4-porpra\Segur.ps1'
        & $s -Nou t1 -Prioritat 1 -Text hola -Confirm:$false | Out-Null
        (Get-Item tiquets\t1.txt).LastWriteTime = (Get-Date).AddDays(-60)
        & $s -NetejaDies 30 -WhatIf; 'tiquets\t1.txt' | Should -Exist
        & $s -NetejaDies 30 -Confirm:$false | Should -Be 't1.txt'; 'tiquets\t1.txt' | Should -Not -Exist
    }
}

Describe 'Finestres' {
    BeforeAll {
        $img = if ($env:CAPTURES) { (New-Item -ItemType Directory -Force $env:CAPTURES).FullName } else { "$TestDrive" }
        $v = "ps$($PSVersionTable.PSVersion.Major)"
        $f = "$TestDrive\instala.exe"; Set-Content $f 'contingut'
        $bona = (Get-FileHash $f).Hash
    }
    It 'Windows Forms: filtra i dibuixa' {
        Invoke-Guio 'gui\Serveis-Forms.ps1' -Captura "$img\forms-$v.png" | Should -Match '\d+ de \d+ serveis'
        "$img\forms-$v.png" | Should -Exist
    }
    It 'Windows Forms: mode fosc' -Skip:($PSVersionTable.PSVersion.Major -lt 7) { [void](Invoke-Guio 'gui\Serveis-Forms.ps1' -Captura "$img\forms-fosc-$v.png" -Fosc); "$img\forms-fosc-$v.png" | Should -Exist }
    It 'WPF: suma correcta' { Invoke-Guio 'gui\Verificador.ps1' -Captura "$img\wpf-$v.png" -Fitxer $f -Suma $bona -Tema Light | Should -Match 'Coincideix: el fitxer' }
    It 'WPF: suma dolenta, fosc' { Invoke-Guio 'gui\Verificador.ps1' -Captura "$img\wpf-fosc-$v.png" -Fitxer $f -Suma ('0' * 64) -Tema Dark | Should -Match 'NO coincideix' }
    It 'Lab 5: auditor amb finestra <_>' -ForEach 'Light', 'Dark' { Invoke-Guio 'lab5-finestra\Auditor-Finestra.ps1' -Captura "$img\auditor-$_-$v.png" -Tema $_ | Should -Match '11 comprovacions' }
}
