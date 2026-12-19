# C · Resolució de problemes

| Problema | Causa probable | Què fer |
| --- | --- | --- |
| `running scripts is disabled on this system` | Política `Restricted` | `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser` |
| Els accents surten com `Ã³` | Guió sense BOM obert amb el 5.1 | Desar-lo en UTF-8 amb BOM |
| `Unexpected token '??'` o `'?'` | Sintaxi de la 7 al 5.1 | Executar amb `pwsh` o escriure-ho amb `if` |
| Una cosa que anava amb `powershell` no va amb `pwsh` | Mòdul només per al 5.1 | `Import-Module X -UseWindowsPowerShell` |
| `Invoke-ScriptAnalyzer is not recognized` | No instal·lat | `Install-PSResource PSScriptAnalyzer` (al 5.1, `Install-Module`) |
| Pester diu `Should: Parameter set cannot be resolved` | S'ha carregat el Pester 3 que porta Windows | `Import-Module Pester -MinimumVersion 5.0` |
| `Access is denied` amb `Enter-PSSession localhost` | Consola sense elevar o usuari sense permís | Administrador, o el grup *Remote Management Users* |
| JEA: `The role capability … was not found` | El mòdul no és a `Program Files\WindowsPowerShell\Modules` | `.\Installa-JEA.ps1` de nou |
| La finestra no surt en un servidor | Server Core no té WPF complet | Fer servir la funció del mòdul en consola |
| La finestra es tanca de cop | Error abans de `ShowDialog` | Executar-la des d'una consola per llegir-lo |
| L'auditor diu `--` | Falten permisos | Consola d'administrador |
