# L2 · Variables i cometes

!!! abstract "En 1 minut"
    Les cometes **dobles** substitueixen variables i les **simples** no. Aquí els espais no parteixen res, al contrari que a
    Bash. La trampa és una altra: els **claudàtors** `[ ]` són comodins, i una ruta que en porti no es troba si no fas
    servir `-LiteralPath`.

## Demo

<div class="demo" data-demo="l02-cometes"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l02-cometes.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l02-cometes.txt"
        ```

## Tipus de dades

```powershell
$nom = 'Anna'                      # text
[int]$intents = 3                  # tipus fixat: assignar-hi «hola» dona error
$servidors = 'dc01', 'alma01'      # llista
$servidors += 'ubu01'
$port = @{ ssh = 22; rdp = 3389 }  # taula clau-valor
$port['ssh']; $port.rdp
[datetime]'2026-12-19'             # any-mes-dia: sense ambigüitat
```

## Textos

| Escrius | Surt |
| --- | --- |
| `"Hola, $nom"` | Hola, Anna |
| `'Hola, $nom'` | Hola, $nom |
| `"Total: $($llista.Count)"` | Propietats i càlculs, amb `$( )` |
| `"${nom}_2026"` | Les claus marquen on acaba el nom |
| `'{0:N1} GB' -f 12.345` | 12.3 GB (o 12,3 segons l'idioma) |
| `@" … "@` i `@' … '@` | Text de diverses línies; el tancament va a l'inici de la línia |

El caràcter d'escapament és l'accent obert: `` `n `` salt de línia, `` `t `` tabulador, `` `$ `` un dòlar.

## *Splatting*: opcions en una taula

```powershell
$regla = @{
    DisplayName   = 'SSH des de gestió'
    Direction     = 'Inbound'
    Protocol      = 'TCP'
    LocalPort     = 22
    RemoteAddress = '10.0.99.0/24'
    Action        = 'Allow'
}
New-NetFirewallRule @regla -WhatIf
```

Més llegible que una línia de 200 caràcters, i es pot revisar a Git canvi per canvi.

!!! danger "🔒 Seguretat: `-Path` o `-LiteralPath`?"
    Amb `-Path`, un nom com `notes[1].txt` és un patró. Si el nom ve d'un usuari, un `*` fa que l'ordre actuï sobre
    **tots** els fitxers. Amb noms que no has escrit tu, sempre `-LiteralPath`:

    ```powershell
    Remove-Item -LiteralPath $fitxer
    ```

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `"$p.Name"` mostra l'objecte sencer i `.Name` | Dins del text, només se substitueix la variable | `"$($p.Name)"` |
| `'10' + 5` dona `105` | Mana el tipus de l'esquerra | `[int]'10' + 5` |
| `Test-Path` diu que no i el fitxer hi és | Claudàtors al nom | `-LiteralPath` |

## Comprova què has après

??? question "`10 + '5'` i `'10' + 5` donen el mateix?"
    No: 15 i `105`. El tipus de l'operand esquerre decideix l'operació.

??? question "Per què l'*splatting* ajuda a revisar seguretat?"
    Cada opció és en una línia: es veu de seguida si falta `RemoteAddress` i la regla queda oberta a tothom.

## Repte

Amb `$f = Get-Item C:\Windows\notepad.exe`, mostra `notepad.exe: X KB, versió Y` en una sola cadena.

??? success "Solució"
    ```powershell
    "$($f.Name): $([int]($f.Length / 1KB)) KB, versió $($f.VersionInfo.ProductVersion)"
    ```
