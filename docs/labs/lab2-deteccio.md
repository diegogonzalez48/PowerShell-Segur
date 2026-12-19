# Lab 2 · Accessos sospitosos

| Camp | Valor |
| --- | --- |
| **Objectiu** | Detectar força bruta, polvorització de contrasenyes i, sobretot, **si han entrat** |
| **Equips** | Qualsevol Windows. Hi ha un CSV d'exemple; el registre real demana administrador |
| **Lliçons** | L1, L4, L6 i L8 |
| **Durada** | 2 h |

## 1. Investiga a mà

```powershell
cd PowerShell-Segur\exemples\lab2-deteccio
$a = Import-Csv accessos-exemple.csv -Delimiter ';'
$a | Group-Object Ip, Id -NoElement | Sort-Object Count -Descending
```

Respon amb la canonada: quines adreces tenen més fallades? Alguna ha acabat entrant? Quina prova **molts usuaris**?

## 2. Tres atacs diferents

| Patró | Com es veu | Per què és difícil |
| --- | --- | --- |
| **Força bruta** | Molts intents, un usuari | Es veu de seguida |
| **Polvorització** | Un intent per usuari, molts usuaris | No bloqueja cap compte: passa per sota del llindar per usuari |
| **Ha entrat** | Fallades i després un 4624 de la mateixa adreça | És el que importa, i queda enterrat entre els altres |

## 3. El detector

```powershell
Import-Module .\Acces.psm1
Import-Csv accessos-exemple.csv -Delimiter ';' | Find-AccesSospitos | Format-Table
```

```text
Gravetat      Ip            Fallades Usuaris HaEntrat
--------      --            -------- ------- --------
SOSPITA       203.0.113.50        12       1
POLVORITZACIO 198.51.100.23        6       6
CRITIC        2001:db8::bad        7       1 joan.serra
```

Al teu equip, com a administrador:

```powershell
Get-Acces -Hores 24 | Find-AccesSospitos -Llindar 10
```

```powershell title="exemples/lab2-deteccio/Acces.psm1"
--8<-- "exemples/lab2-deteccio/Acces.psm1"
```

## 4. Prova-ho de debò (laboratori aïllat)

Des d'una altra VM **teva**, falla la contrasenya d'escriptori remot sis vegades. Comprova que hi surt. Quin tipus d'accés
(`LogonType`) té? Per què no és sempre 10?

!!! danger "🔒 Marc ètic"
    Només contra màquines teves, a la xarxa aïllada del laboratori i amb el compromís ètic signat.

## Preguntes

1. Per què es llegeix l'XML pel nom dels camps i no `Message`?
2. Per què `$doc.XmlResolver = $null`?
3. Es descarten els accessos amb adreça `-`. Què ens podem perdre?
4. Un bloqueig automàtic per adreça, qui podria perjudicar?

## Ampliació

- Una llista d'adreces de confiança.
- Una tasca programada cada 15 minuts que escrigui un esdeveniment propi si hi ha un `CRITIC`.
- Compara-ho amb el que detecta Wazuh.
