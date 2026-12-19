# G5 · Seguretat i accessibilitat

!!! abstract "En 1 minut"
    Una eina amb finestra acaba a mans de gent que no n'ha llegit el codi. No ha de demanar més permisos dels que cal, no ha de
    creure's el que s'hi escriu i l'ha de poder fer servir tothom, també **sense ratolí** i sense distingir colors.

## 🔒 Seguretat

| Error | Què pot passar | Què fer |
| --- | --- | --- |
| Executar-la tota com a administrador | Un quadre «Obrir fitxer» elevat permet obrir una consola d'administrador | Finestra d'usuari normal, i [JEA](../labs/lab3-jea.md) o una tasca concreta per a la part elevada |
| Contrasenya en un `TextBox` | Es veu, i es pot copiar | `PasswordBox` i la propietat `SecurePassword` |
| `Invoke-Expression` amb el que s'ha escrit | Injecció | Paràmetres ([L8](../l08-injeccio.md)) |
| Carregar XAML baixat o d'una carpeta de tothom | **El XAML pot crear objectes i executar programes** | Al costat del guió, en una carpeta on només escrigui un administrador |
| Ensenyar l'error sencer | Dona rutes, usuaris i servidors | Missatge clar en pantalla i detall al registre |
| «Amagar» una opció per seguretat | No protegeix res | Comprovar el permís on es fa la feina |

### On instal·lar-la

```powershell
# Com a administrador. Els usuaris la poden executar, però no canviar
$desti = Join-Path $env:ProgramFiles 'EinesASIX\Verificador'
New-Item -ItemType Directory $desti -Force
Copy-Item .\Verificador.ps1, .\Verificador.xaml $desti
```

Accés directe, sense la finestra negra de la consola:

```text
"C:\Program Files\PowerShell\7\pwsh.exe" -NoProfile -WindowStyle Hidden -File "C:\Program Files\EinesASIX\Verificador\Verificador.ps1"
```

Amb `-NoProfile`, el perfil de l'usuari no hi pot afegir res. No hi posis `-ExecutionPolicy Bypass`: signa el guió
([L10](../l10-signatura.md)).

!!! warning "Convertir-ho en un .exe no amaga el codi"
    Les eines que empaqueten un `.ps1` en un executable el deixen extreure fàcilment, i els antivirus en desconfien. No hi
    posis secrets pensant que no es veuran.

## ♿ Accessibilitat

| Comprova | Com |
| --- | --- |
| Tot es pot fer amb el teclat | ++tab++ en ordre lògic, lletres d'accés (`_Comprova`), ++enter++ amb `IsDefault` |
| Cada camp té nom | `Label` amb `Target`, o `AutomationProperties.Name` |
| El color no és l'única pista | «OK», «MAL», ✔ i ✖, a més del verd i el vermell |
| Es llegeix amb text gran | Mida automàtica (`Auto`, `*`), `TextWrapping="Wrap"` |
| El lector de pantalla s'assabenta del resultat | `AutomationProperties.LiveSetting` |

Prova-ho: desendolla el ratolí i fes servir l'eina; després obre el Narrador (++win+ctrl+enter++).

## Comprova què has après

??? question "Per què és perillós un XAML que ve de fora?"
    `XamlReader` crea qualsevol objecte .NET que hi digui, inclosos els que engeguen processos. És codi, no una imatge.

??? question "L'auditor necessita ser administrador per a algunes comprovacions. Obrim tota la finestra elevada?"
    Per a una eina que només llegeix i la fa servir un administrador, és acceptable. Si la fan servir altres, millor que un
    servei o un punt JEA faci l'auditoria i la finestra només n'ensenyi el resultat.
