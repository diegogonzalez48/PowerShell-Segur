# L10 · Execució i signatura

!!! abstract "En 1 minut"
    La **política d'execució** no és una barrera de seguretat: evita que executis un guió sense voler, i se salta amb un
    paràmetre. La **signatura** sí que aporta alguna cosa: diu qui ha fet el guió i si algú l'ha tocat. I qui de veritat
    decideix què es pot executar és **App Control** de Windows.

## Demo

<div class="demo" data-demo="l10-signatura"></div>

??? example "La demo en text"
    === "PowerShell 7.6"

        ```text
        --8<-- "docs/demos/ps7/l10-signatura.txt"
        ```

    === "Windows PowerShell 5.1"

        ```text
        --8<-- "docs/demos/ps5/l10-signatura.txt"
        ```

## Les polítiques d'execució

| Política | Demana signatura |
| --- | --- |
| `Restricted` | No executa cap guió (per defecte a Windows 11) |
| `RemoteSigned` | Només als guions baixats d'internet (per defecte a Windows Server) |
| `AllSigned` | A tots |
| `Bypass` | A cap, i no avisa |

```powershell
Get-ExecutionPolicy -List                                       # mana la primera que estigui definida
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
Unblock-File .\eina.ps1                                         # només després d'haver-lo llegit
```

## Signar amb la CA del centre

Un certificat autosignat, com el de la demo, només serveix per provar. A l'organització:

1. L'administrador de la CA publica una plantilla de **signatura de codi** i la dona a qui toca.
2. Es distribueix el certificat a *Editors de confiança* per GPO.
3. Es signa, amb segell de temps perquè valgui quan caduqui el certificat:

```powershell
$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Select-Object -First 1
Set-AuthenticodeSignature .\copia.ps1 -Certificate $cert -HashAlgorithm SHA256 -TimestampServer $servidorDeTemps
```

## Les capes de debò

| Capa | Què fa |
| --- | --- |
| **App Control** (abans WDAC) o AppLocker | Només s'executa el que és a la llista |
| **Mode de llenguatge restringit** | Els guions no autoritzats no arriben a .NET ni a l'API de Windows |
| **AMSI** | L'antivirus veu el codi just abans d'executar-se, encara que vingui amagat |
| **Registre de blocs** | Queda escrit què s'ha executat ([L11](l11-registre.md)) |
| **JEA** | En remot, només unes ordres ([lab 3](labs/lab3-jea.md)) |

!!! danger "🔒 Seguretat: posar el mode a mà no protegeix"
    A la demo canviem `LanguageMode` per veure'n l'efecte, però qui pot obrir un altre PowerShell torna a tenir-ho tot. Només
    val quan l'imposa App Control. I si al Server encara hi ha el motor **PowerShell 2.0**, treu-lo: no té AMSI ni registre.

## Errors típics

| Missatge | Causa | Solució |
| --- | --- | --- |
| `running scripts is disabled on this system` | `Restricted` | `RemoteSigned` per al teu usuari |
| `is not digitally signed` en un guió teu | Ve d'una carpeta de xarxa o d'un zip baixat | `Unblock-File`, o signar-lo |
| `HashMismatch` després de signar | L'editor o Git han canviat els finals de línia | `*.ps1 text eol=crlf` al `.gitattributes` i signar al final |

## Comprova què has après

??? question "Un company diu: «tenim AllSigned, ningú no pot executar res nostre sense signar». És cert?"
    No. `-ExecutionPolicy Bypass`, enganxar el codi a la consola o `-Command` se la salten.

??? question "Què demostra una signatura vàlida?"
    Qui ha signat i que el fitxer no ha canviat. No demostra que el guió sigui segur.

## Repte

Llista els guions de `C:\Scripts` que no tenen una signatura vàlida, amb el motiu.

??? success "Solució"
    ```powershell
    Get-ChildItem C:\Scripts -Recurse -Include *.ps1, *.psm1 | Get-AuthenticodeSignature |
      Where-Object Status -ne 'Valid' | Select-Object Status, Path
    ```
