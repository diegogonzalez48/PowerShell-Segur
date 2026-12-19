# Acces.psm1 — detecta força bruta i polvorització de contrasenyes als accessos de Windows.
Set-StrictMode -Version Latest

function ConvertFrom-EsdevenimentAcces {
    <#
    .SYNOPSIS
        Converteix un esdeveniment 4624/4625 del registre Security en un objecte senzill.
    .DESCRIPTION
        Llegeix cada camp PEL NOM des de l'XML. No retalla el missatge: canvia amb l'idioma i conté text
        (el nom d'usuari) que escriu l'atacant.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory, ValueFromPipeline)][string]$Xml)
    process {
        $doc = [System.Xml.XmlDocument]::new()
        $doc.XmlResolver = $null                 # mai no es carreguen recursos externs
        $doc.LoadXml($Xml)
        $camps = @{}
        foreach ($d in $doc.GetElementsByTagName('Data')) { $camps[$d.GetAttribute('Name')] = $d.InnerText }
        [pscustomobject]@{
            Hora   = [datetime]::Parse($doc.Event.System.TimeCreated.SystemTime, [cultureinfo]::InvariantCulture)
            Id     = [int]$doc.GetElementsByTagName('EventID')[0].InnerText
            Usuari = $camps['TargetUserName']
            Ip     = $camps['IpAddress']
            Tipus  = [int]$camps['LogonType']
        }
    }
}

function Get-Acces {
    <#
    .SYNOPSIS
        Llegeix els accessos correctes i fallits per xarxa (tipus 3) i escriptori remot (tipus 10). Cal ser administrador.
    #>
    [CmdletBinding()]
    param([ValidateRange(1, 720)][int]$Hores = 24)
    $filtre = @{ LogName = 'Security'; Id = 4624, 4625; StartTime = (Get-Date).AddHours(-$Hores) }
    Get-WinEvent -FilterHashtable $filtre -ErrorAction SilentlyContinue |
        ForEach-Object { $_.ToXml() } | ConvertFrom-EsdevenimentAcces | Where-Object Tipus -in 3, 10
}

function Find-AccesSospitos {
    <#
    .SYNOPSIS
        Agrupa accessos per adreça i torna les sospitoses.
    .DESCRIPTION
        Gravetat: SOSPITA (moltes fallades), POLVORITZACIO (molts usuaris, poques fallades cadascun) o
        CRITIC (després de les fallades, la mateixa adreça ha entrat).
    .EXAMPLE
        Get-Acces -Hores 24 | Find-AccesSospitos -Llindar 10
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)][psobject]$Acces,
        [ValidateRange(1, 100000)][int]$Llindar = 5
    )
    begin { $tots = [System.Collections.Generic.List[object]]::new() }
    process { $tots.Add($Acces) }
    end {
        $ambIp = $tots | Where-Object { $_.Ip -and $_.Ip -ne '-' }
        foreach ($grup in $ambIp | Group-Object Ip) {
            $ordenats = @($grup.Group | Sort-Object { [datetime]$_.Hora })
            $fallades = 0
            $entrada = $null
            foreach ($a in $ordenats) {
                if ([int]$a.Id -eq 4625) { $fallades++ }
                elseif ($fallades -ge $Llindar -and -not $entrada) { $entrada = $a }
            }
            if ($fallades -lt $Llindar) { continue }
            $usuaris = @($ordenats | Where-Object { [int]$_.Id -eq 4625 } | Select-Object -ExpandProperty Usuari | Sort-Object -Unique)
            [pscustomobject]@{
                Gravetat = if ($entrada) { 'CRITIC' } elseif ($usuaris.Count -ge $Llindar -and $fallades / $usuaris.Count -lt 3) { 'POLVORITZACIO' } else { 'SOSPITA' }
                Ip       = $grup.Name
                Fallades = $fallades
                Usuaris  = $usuaris.Count
                HaEntrat = if ($entrada) { $entrada.Usuari } else { '' }
            }
        }
    }
}

Export-ModuleMember -Function ConvertFrom-EsdevenimentAcces, Get-Acces, Find-AccesSospitos
