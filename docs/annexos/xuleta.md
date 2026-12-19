# B · Full de referència

## De Bash a PowerShell

| Vull… | Bash | PowerShell |
| --- | --- | --- |
| Filtrar | `grep error f` | `Select-String error f` |
| Triar columnes | `awk '{print $1}'` | `Select-Object Nom` |
| Comptar repetits | `sort | uniq -c` | `Group-Object` |
| Veure el final | `tail -f f` | `Get-Content f -Tail 10 -Wait` |
| Codi de l'última ordre | `$?` | `$?` (cert o fals) i `$LASTEXITCODE` |
| Variable d'entorn | `$HOME` | `$env:USERPROFILE` |
| Aturar si falla | `set -e` | `$ErrorActionPreference = 'Stop'` |
| Variables no definides | `set -u` | `Set-StrictMode -Version Latest` |
| Assajar | — | `-WhatIf` |
| Temporal | `mktemp` | `New-TemporaryFile` |

## Segur o insegur

| ❌ | ✅ |
| --- | --- |
| `Invoke-Expression "Get-Item $x"` | `Get-Item -LiteralPath $x` |
| `cmd /c "programa $x"` | `programa $x` |
| `$llista -ne 'x'` per decidir | `$llista -notcontains 'x'` |
| `$x -eq $null` | `$null -eq $x` |
| `$text -gt 5` | `[int]$text -gt 5` |
| `-match '^[a-z]+$'` | `-match '^[a-z]+\z'` |
| `catch { }` | `catch { Write-Error … }` |
| `ConvertTo-SecureString 'clau' -AsPlainText` | `Import-Clixml`, gMSA, SecretManagement |
| `"$carpeta\*"` sense comprovar | `if (-not $carpeta) { throw }` |
| `TrustedHosts = *` | Kerberos o HTTPS |
| `iwr … | iex` | Baixar, verificar, llegir, executar |

## 5.1 i 7.6

| Cosa | 5.1 | 7.6 |
| --- | --- | --- |
| `??`, `?.`, `&&`, `condició ? a : b` | No | Sí |
| `ForEach-Object -Parallel` | No | Sí |
| Codificació per defecte | ANSI / UTF-16 | UTF-8 sense BOM |
| `Get-EventLog`, `Get-WmiObject` | Sí | No: `Get-WinEvent`, `Get-CimInstance` |
| Errors de programes externs | `$LASTEXITCODE` | També `$PSNativeCommandUseErrorActionPreference` |
| Tema Fluent a WPF | No | Sí |

## Finestres

```powershell
Add-Type -AssemblyName PresentationFramework
$w = [System.Windows.Markup.XamlReader]::Parse((Get-Content .\w.xaml -Raw -Encoding UTF8))
if ($w.PSObject.Properties['ThemeMode']) { $w.ThemeMode = [System.Windows.ThemeMode]::new('System') }
$w.FindName('Boto').Add_Click({ … })
[void]$w.ShowDialog()
```
