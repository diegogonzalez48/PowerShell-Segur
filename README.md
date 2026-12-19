# PowerShell segur

**🌐 Web: <https://diegogonzalez48.github.io/PowerShell-Segur/>**

Curs de **PowerShell** amb demos i **seguretat des del primer guió**, i una ampliació per fer **finestres** amb Windows Forms i
WPF. Provat a **Windows Server 2025** amb PowerShell 7.6 LTS i Windows PowerShell 5.1. CFGS ASIX, perfil professional en
ciberseguretat (material de suport per a 0374, 0378, C037, C038 i 0379).

| Part | Contingut |
| --- | --- |
| [L0–L5](docs/l00-que-es.md) | Versions, objectes, cometes, condicions, fitxers, funcions |
| [L6–L7](docs/l06-esdeveniments.md) | Esdeveniments i control d'errors |
| [L8–L12](docs/l08-injeccio.md) | Injecció, secrets, signatura, registre i JEA, qualitat |
| [Labs 1–4](docs/labs/lab1-auditor.md) | Auditor, accessos sospitosos, JEA, exercici porpra |
| [Ampliació](docs/gui/g1-triar.md) | Windows Forms, WPF amb tema Fluent, fils, seguretat, auditor amb finestra |

## Les demos i les proves

```powershell
git clone https://github.com/diegogonzalez48/PowerShell-Segur.git
cd PowerShell-Segur
.\exemples\demos\demo.ps1 l08        # pas a pas, per projectar
.\exemples\demos\demo.ps1 -Prova     # comprova que tot surt com diuen els apunts
Invoke-Pester proves                 # cal Pester 5
```

**Provat el 19/12/2026** a les màquines `windows-2025` de GitHub, amb les dues versions: demos, laboratoris 1, 2 i 4, finestres
i punt JEA amb un usuari sense privilegis. **No provat encara:** en un domini, a Windows 11, i l'ús a mà de les finestres
(quadres d'obrir i desar, Narrador).

`exemples/lab4-porpra/Vulnerable.ps1` és **insegur a propòsit**. `proves/Prova-JEA.ps1` només és per a màquines d'un sol ús.

## Web

Es genera amb [Zensical](https://zensical.org/) i es publica a GitHub Pages amb cada `push` a `main` (Settings → Pages →
Source: GitHub Actions). En local:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve
```

## Manteniment

| Component | Versió | Fi de suport |
| --- | --- | --- |
| PowerShell 7.6 LTS (contingut) | 7.6.11 | 14/11/2028 |
| asciinema-player | 3.19.0, a `docs/assets/asciinema/` (Apache 2.0) | — (actualització manual) |
| Zensical | 0.1.5 (beta, MIT) | — |
| Python (CI) | 3.14 | 31/10/2030 |
| Actions | fixades per SHA | Node 24: 30/04/2028 |

- `proves.yml`: demos, proves i finestres a `windows-2025`, a cada canvi i l'1 de cada mes.
- `grava.yml`: a mà; torna a gravar demos i captures a la branca `gravacions`.
- `auditoria.yml`: `pip-audit` i enllaços (lychee). Dependabot, cada dilluns.
- Els `.ps1` es desen en UTF-8 **amb BOM**: sense, el 5.1 trenca els accents.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
