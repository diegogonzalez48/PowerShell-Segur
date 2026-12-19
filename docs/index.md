# PowerShell segur

Aprèn **PowerShell** de zero fins a fer eines d'administració per a Windows, amb **finestra** i tot, i amb la
**seguretat des del primer guió**. Les demos s'han executat de debò a **Windows Server 2025**, amb **PowerShell 7.6 LTS** i
amb **Windows PowerShell 5.1**. CFGS ASIX, perfil professional en ciberseguretat. Curs 2026-27.

!!! abstract "En 1 minut"
    PowerShell és l'eina amb què s'administra Windows… i una de les que més fan servir els atacants, perquè ja hi és i ho
    pot fer tot. Aquí l'aprendràs des dels dos costats: com es fa la feina i com es fa sense deixar una porta oberta.

## Així comença: un usuari bloquejat que entra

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

## Com funciona cada lliçó

| Bloc | Per a què serveix |
| --- | --- |
| **En 1 minut** | La idea principal |
| **Demo** ▶ | Les ordres gravades, amb una pestanya per a cada versió |
| **🔒 Seguretat** | El que un atacant aprofitaria i com evitar-ho |
| **Errors típics** | Els problemes que es troba tothom |
| **Comprova què has après** i **Repte** | Preguntes i exercici amb la solució amagada |

Les demos també es poden executar pas a pas al teu equip ([annex D](annexos/demos.md)):

```powershell
git clone https://github.com/diegogonzalez48/PowerShell-Segur.git
cd PowerShell-Segur\exemples\demos
.\demo.ps1 l03
```

## Ruta d'aprenentatge

| Bloc | Lliçó | Aprendràs a… | Temps |
| --- | --- | --- | --- |
| 1 · Primeres passes | [L0 · Què és?](l00-que-es.md) | Triar versió i instal·lar-la | 30 min |
| | [L1 · Objectes](l01-objectes.md) | Filtrar i ordenar sense retallar text | 60 min |
| | [L2 · Variables i cometes](l02-cometes.md) | Construir textos i rutes sense sorpreses | 45 min |
| | [L3 · Condicions](l03-condicions.md) | Comparar bé i denegar per defecte | 45 min |
| | [L4 · Bucles i fitxers](l04-fitxers.md) | Tractar carpetes i CSV, i assajar amb `-WhatIf` | 60 min |
| | [L5 · Funcions](l05-funcions.md) | Fer ordres pròpies que validen les entrades | 60 min |
| 2 · Guions que aguanten | [L6 · Esdeveniments](l06-esdeveniments.md) | Investigar els registres de Windows | 60 min |
| | [L7 · Errors](l07-errors.md) | Aturar-se quan toca | 60 min |
| 3 · Ciberseguretat | [L8 · Injecció](l08-injeccio.md) | Impedir que una dada es torni codi | 60 min |
| | [L9 · Secrets](l09-secrets.md) | Desar credencials amb DPAPI i SecretManagement | 60 min |
| | [L10 · Signatura](l10-signatura.md) | Signar guions i entendre què protegeix cada capa | 60 min |
| | [L11 · Registre, remot i JEA](l11-registre.md) | Deixar rastre i delegar sense fer administradors | 60 min |
| | [L12 · Qualitat](l12-qualitat.md) | Mòduls, PSScriptAnalyzer i Pester | 60 min |
| 4 · Laboratoris | [Labs 1 a 4](labs/lab1-auditor.md) | Auditor, detecció, JEA i exercici porpra | 8 h |
| 5 · Ampliació | [Finestres](gui/g1-triar.md) | Windows Forms i WPF amb aspecte de Windows 11 | 8 h |

Unes **20 hores** de curs i **8 més** d'ampliació. Curs curt: L1, L3, L5, L7, L8 i el [lab 4](labs/lab4-porpra.md).

## Què necessites

- Una VM amb Windows Server 2025 o Windows 11, **amb instantània feta**. Es pot crear amb
  [Vagrant segur](https://diegogonzalez48.github.io/Vagrant-Segur/) o a Proxmox.
- Un **usuari normal** per a les lliçons. Només els labs 1 a 3 demanen administrador en algun pas.

## Versions de referència (desembre de 2026)

| Component | Versió | Suport |
| --- | --- | --- |
| PowerShell 7.6 LTS | 7.6.11, sobre .NET 10 | Fins al 14/11/2028 |
| PowerShell 7.7 | Sobre .NET 11 | Versió estàndard, no LTS |
| PowerShell 7.4 i 7.5 | — | **Acabat** el 10/11/2026: cal actualitzar-les |
| Windows PowerShell 5.1 | Inclòs a Windows | El de Windows; ja no rep funcions noves |
| PSScriptAnalyzer / Pester | 1.25 / 5.9 | — |

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència
    [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). El reproductor de les demos és
    [asciinema-player](https://github.com/asciinema/asciinema-player) (Apache 2.0). Windows i PowerShell són marques de Microsoft.
