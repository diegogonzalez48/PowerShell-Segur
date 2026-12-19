# L3 · Condicions

!!! abstract "En 1 minut"
    Els operadors són paraules: `-eq`, `-gt`, `-like`. I tenen una particularitat perillosa: si a l'esquerra hi ha una
    **llista**, no responen sí o no, sinó que **filtren**. Una comprovació de permisos mal escrita deixa entrar qui no toca.

## Demo

<div class="demo" data-demo="l03-condicions"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l03-condicions.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l03-condicions.txt"
        ```

## Operadors

| Operador | Pregunta | Exemple |
| --- | --- | --- |
| `-eq` `-ne` `-gt` `-ge` `-lt` `-le` | Igual, diferent, més gran… | `$n -ge 18` |
| `-like` | S'assembla a (amb `*` i `?`) | `$nom -like 'dc*'` |
| `-match` | Compleix una expressió regular | `$ip -match '^\d+\.'` |
| `-contains` / `-in` | La llista conté / és a la llista | `'admin' -in $rols` |
| `-and` `-or` `-not` | Combinar | |

Cap distingeix majúscules. Amb una `c` al davant, sí: `-ceq`, `-cmatch`.

## `$null`, sempre a l'esquerra

```powershell
if ($null -eq $resultat) { 'No hi ha res' }
```

Amb `$resultat -eq $null`, si `$resultat` és una llista, filtra en comptes de respondre.

## `switch`

```powershell
switch -Wildcard ($equip) {
    'dc*'   { 'controlador de domini'; break }
    'alma*' { 'Linux'; break }
    default { throw "Equip desconegut: $equip" }
}
```

Sense `break` continua provant els casos següents.

!!! danger "🔒 Seguretat: comparar llistes"
    `$rols -ne 'bloquejat'` torna **els altres rols**, i una llista no buida és certa. Per preguntar si un valor hi és:

    ```powershell
    if ($rols -contains 'bloquejat') { throw 'Accés denegat' }
    if ($rols -notcontains 'admin')  { throw 'Accés denegat' }     # millor: exigir el que cal
    ```

    I converteix els números que arriben com a text: `[int]$edat -ge 18`.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `if ($a = 5)` sempre és cert | `=` assigna | `-eq` |
| `>` crea un fitxer que es diu `5` | És una redirecció | `-gt` |
| `'False'` és cert | Qualsevol text no buit ho és | `[bool]::Parse($text)` |

## Comprova què has après

??? question "Què torna `1, 2, 3 -eq 2`?"
    `2`: filtra la llista. No torna `True`.

??? question "Per què `'9' -ge 18` és cert?"
    A l'esquerra hi ha un text, i el 18 es converteix en `'18'`. Comparats com a text, «9» va després d'«1».

## Repte

Funció `Test-Acces` que rebi una llista de rols i torni `$true` només si hi ha `admin` o `tecnic` i **no** hi ha
`bloquejat`.

??? success "Solució"
    ```powershell
    function Test-Acces([string[]]$Rols) {
        if ($Rols -contains 'bloquejat') { return $false }
        ($Rols -contains 'admin') -or ($Rols -contains 'tecnic')
    }
    ```
