# Lab 5 · L'auditor amb finestra

| Camp | Valor |
| --- | --- |
| **Objectiu** | Posar una finestra moderna a l'auditor del [lab 1](../labs/lab1-auditor.md), que no es congeli i que no en dupliqui el codi |
| **Equips** | Windows 11 o Windows Server 2025 amb escriptori, PowerShell 7.6 |
| **Lliçons** | G3, G4 i G5 |
| **Durada** | 3 h |

=== "Clar"

    ![Auditor amb resultats en una taula, tema clar](../captures/auditor-Light-ps7.png)

=== "Fosc"

    ![Auditor en mode fosc](../captures/auditor-Dark-ps7.png)

=== "Windows PowerShell 5.1"

    ![El mateix auditor amb l'aspecte clàssic](../captures/auditor-Light-ps5.png)

Les captures són d'un Windows Server 2025 de GitHub, que té el Defender desactivat: el vermell és de debò.

## 1. Executa'l

```powershell
cd PowerShell-Segur\exemples\lab5-finestra
.\Auditor-Finestra.ps1
```

Obre'l com a usuari i després com a administrador. Quines files canvien?

## 2. Llegeix-lo

Busca al codi, i explica amb les teves paraules:

1. On es carrega el mòdul del lab 1 i per què el camí va amb `AddArgument`.
2. Quin fil afegeix files a la llista.
3. Què passa si tanques la finestra a mitja auditoria.
4. Com sap el color de cada estat. (Pista: no és al PowerShell.)

```powershell title="exemples/lab5-finestra/Auditor-Finestra.ps1"
--8<-- "exemples/lab5-finestra/Auditor-Finestra.ps1"
```

??? example "El disseny (XAML)"
    ```xml title="exemples/lab5-finestra/Auditor.xaml"
    --8<-- "exemples/lab5-finestra/Auditor.xaml"
    ```

## 3. Millora'l (tria'n dues)

- Un filtre per veure només `MAL` i `AVIS`.
- La **pista** per arreglar-ho en passar-hi el ratolí per sobre. Ja és a l'objecte: `Pista`.
- Un camp per auditar un altre equip amb `Invoke-Command`. Valida'n el nom.
- El botó «Atura» de la [G4](g4-fils.md).

## 4. Comprova-ho

- [ ] Es pot fer servir tot amb el teclat
- [ ] Es llegeix en clar i en fosc
- [ ] La finestra es pot moure mentre treballa
- [ ] En tancar-la a mitges no queda cap `pwsh` viu (`Get-Process pwsh`)
- [ ] Les proves passen: `Invoke-Pester proves`

## Què s'entrega

El codi, dues captures (clar i fosc) i mig full: què has canviat, i per què la lògica de l'auditoria **no** és dins de la
finestra.
