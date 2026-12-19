# Vulnerable.ps1 — GUIÓ INSEGUR A PROPÒSIT (laboratori 4). No el facis servir enlloc més.
# Gestiona tiquets: .\Vulnerable.ps1 nou NOM PRIORITAT TEXT | cerca TEXT | neteja DIES
param($Accio, $A, $B, $C)

$Carpeta = ".\tiquets"
$Clau = "Hivern2026"

switch ($Accio) {
    "nou" {
        mkdir $Carpeta -Force | Out-Null
        if ($B -gt 5) { "Prioritat màxima: 5"; exit }
        "prioritat=$B text=$C" > "$Carpeta\$A.txt"
        cmd /c "echo $A >> $Carpeta\index.log"
        "Tiquet $A creat"
    }
    "cerca" {
        iex "Get-ChildItem $Carpeta\*.txt | Where-Object { (Get-Content `$_) -like '*$A*' } | ForEach-Object Name"
    }
    "neteja" {
        $resposta = Read-Host "Clau"
        if ($resposta -eq $Clau) {
            cd $Carpeta
            Get-ChildItem | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$A) } | Remove-Item -Recurse -Force
            "Net"
        }
    }
}
