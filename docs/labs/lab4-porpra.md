# Lab 4 · Porpra: trencar i arreglar

| Camp | Valor |
| --- | --- |
| **Objectiu** | Trobar i explotar els forats d'un guió, arreglar-los i **demostrar** que ja no hi són |
| **Equips** | Una VM de proves, amb un **usuari normal** |
| **Lliçons** | Totes, sobretot L3, L7, L8 i L9 |
| **Durada** | 2 h, per parelles |

!!! danger "🔒 Només al laboratori"
    `Vulnerable.ps1` és insegur a propòsit. Executa'l en una VM de proves, sense elevar, i no n'aprofitis cap tros.

## 1. El guió

```powershell title="exemples/lab4-porpra/Vulnerable.ps1"
--8<-- "exemples/lab4-porpra/Vulnerable.ps1"
```

```powershell
cd PowerShell-Segur\exemples\lab4-porpra
.\Vulnerable.ps1 nou t1 3 'no va la impressora'
.\Vulnerable.ps1 cerca impressora
```

## 2. Equip vermell (40 min)

Troba tots els forats que puguis, amb accions inofensives (`New-Item PIRATA`).

| Forat | Línia | Ordre que ho demostra | Què podria fer un atacant |
| --- | --- | --- | --- |
| | | | |

??? tip "Pistes"
    - N'hi ha com a mínim **set**.
    - Passa-hi PSScriptAnalyzer. Quins troba i quins no?
    - Què passa amb un tiquet que es diu `..\fora`?
    - I si la prioritat no és un número?
    - On s'executa `Remove-Item -Recurse` si `cd` falla?

## 3. Equip blau (50 min)

Arregla'l. Després, intercanvieu els guions i torneu a provar els mateixos atacs.

??? success "Els forats"
    | Forat | Demostració | Lliçó |
    | --- | --- | --- |
    | `iex` amb el text de la cerca | `cerca "x*' }; New-Item PIRATA; { '"` | L8 |
    | `cmd /c` amb el nom | `nou 'a&mkdir PIRATA&rem' 3 hola` | L8 |
    | Escriure fora de la carpeta | `nou ..\fora 3 hola` | L8 |
    | Clau escrita al codi | `Select-String Clau Vulnerable.ps1` | L9 |
    | Prioritat sense tipus | `nou t2 'urgent' hola`: compara com a text o ho accepta tot | L3 |
    | `cd` que falla i després esborra, recursivament | `neteja` sense la carpeta `tiquets` | L7 |
    | Sobreescriu tiquets existents | `nou t1 …` dues vegades | L4 |
    | Sense validació, ajuda ni `-WhatIf` | `neteja 0` ho esborra gairebé tot | L5 |

??? success "Una solució"
    ```powershell title="exemples/lab4-porpra/Segur.ps1"
    --8<-- "exemples/lab4-porpra/Segur.ps1"
    ```

## 4. Demostra-ho

Converteix cada atac en una prova de Pester. Les del curs comproven les dues coses: que el vulnerable **cau** i que el segur
**aguanta**.

```powershell
Invoke-Pester ..\..\proves -FullNameFilter '*porpra*' -Output Detailed
```

## Què s'entrega

1. La taula de l'equip vermell.
2. El guió arreglat, amb PSScriptAnalyzer net.
3. Una prova per forat.
4. Mig full: quin forat és el més greu si el guió l'executés una tasca programada com a SYSTEM, i per què.
