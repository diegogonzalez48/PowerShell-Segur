# Lab 1 · Auditor de Windows

| Camp | Valor |
| --- | --- |
| **Objectiu** | Un mòdul que **només llegeix** i diu, amb un semàfor, si un Windows té errors bàsics de seguretat |
| **Equips** | Windows Server 2025 o Windows 11 |
| **Lliçons** | L1–L7 i L12 |
| **Durada** | 2 h |

## 1. Executa'l

```powershell
cd PowerShell-Segur\exemples\lab1-auditor
Import-Module .\Auditor.psm1
Get-AuditoriaWindows | Format-Table Estat, Comprovacio, Detall -AutoSize
Get-AuditoriaWindows | Where-Object Estat -in 'MAL', 'AVIS' | Format-List
Get-AuditoriaWindows | Export-Csv "auditoria-$env:COMPUTERNAME.csv" -NoTypeInformation -Encoding UTF8
```

`--` vol dir **no ho he pogut comprovar**, sovint per falta de permisos. No és un OK.

## 2. Com està fet

Cada comprovació és una **dada** en una llista: nom, bloc de codi i pista. Afegir-ne una no toca la resta del programa.

```powershell title="exemples/lab1-auditor/Auditor.psm1"
--8<-- "exemples/lab1-auditor/Auditor.psm1"
```

Fixa't en el compte de convidat: es busca pel **SID** acabat en `-501`, no pel nom, que canvia amb l'idioma.

## 3. Fes-lo fallar

En una VM **amb instantània feta**, com a administrador:

```powershell
Set-NetFirewallProfile -Profile Public -Enabled False
Set-SmbServerConfiguration -RequireSecuritySignature $false -Force
Get-AuditoriaWindows -Nom 'Tallafocs', 'Signatura*' | Format-Table
```

(L'última línia dona un error: `-Nom` només accepta un text. Arregla la funció perquè n'accepti uns quants.) Després, torna a la
instantània.

## 4. Diversos equips

```powershell
$equips = 'dc01', 'fs01'
Invoke-Command -ComputerName $equips -FilePath .\Auditor.psm1     # per què això no dona cap resultat?
```

??? tip "Pista"
    Carrega les funcions a l'altre equip, però ningú les crida. I `Export-ModuleMember` només val dins d'un mòdul. Copia el
    mòdul als equips, o envia'n el contingut amb una sessió (`New-PSSession` i `Copy-Item -ToSession`).

## Preguntes

1. Per què la funció torna objectes i no text amb colors?
2. Què passaria si el `catch` posés `OK`?
3. Quina comprovació és més fàcil d'enganyar per algú que ja és administrador?

## Ampliació

- Afegeix: BitLocker, Credential Guard, comptes amb contrasenya que no caduca.
- Escriu-ne les proves amb `Mock`.
- Posa-hi finestra: [lab 5](../gui/lab5-finestra.md).
