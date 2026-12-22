$ErrorActionPreference = 'Stop'
$nomePak = 'pakchunk99-PTBR_P.pak'
$origem = Join-Path $PSScriptRoot $nomePak
$nomeJogo = 'Fate EXTRA Record Demo'

function Escrever($t, $cor = 'White') { Write-Host $t -ForegroundColor $cor }

Escrever '=== Fate/EXTRA Record (Demo) - Tradução PT-BR ===' Cyan
Escrever 'Tradução por @kawo_kaiyo (twt)' Cyan
Escrever ''

if (-not (Test-Path $origem)) {
    Escrever "Arquivo $nomePak não encontrado ao lado deste instalador." Red
    Escrever 'Extraia TODOS os arquivos do RAR antes de instalar.' Red
    exit 1
}

function Jogo-Valido($p) {
    return ($p -and (Test-Path (Join-Path $p 'Record.exe')) -and (Test-Path (Join-Path $p 'Record\Content\Paks')))
}

# 1) Procura a pasta do jogo
$candidatos = New-Object System.Collections.Generic.List[string]
$candidatos.Add((Split-Path $PSScriptRoot -Parent))
$candidatos.Add($PSScriptRoot)

$bibliotecas = New-Object System.Collections.Generic.List[string]
try {
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath
    if ($steam) { $bibliotecas.Add(($steam -replace '/', '\')) }
} catch { }
foreach ($b in @('C:\Program Files (x86)\Steam', 'C:\Program Files\Steam')) { $bibliotecas.Add($b) }
foreach ($b in @($bibliotecas)) {
    $vdf = Join-Path $b 'steamapps\libraryfolders.vdf'
    if (Test-Path $vdf) {
        foreach ($linha in (Get-Content $vdf)) {
            if ($linha -match '"path"\s+"([^"]+)"') { $bibliotecas.Add(($matches[1] -replace '\\\\', '\')) }
        }
    }
}
foreach ($b in $bibliotecas) { $candidatos.Add((Join-Path $b "steamapps\common\$nomeJogo")) }

$pasta = $null
foreach ($c in $candidatos) { if (Jogo-Valido $c) { $pasta = $c; break } }

# 2) Se não achou, pergunta
if (-not $pasta) {
    Escrever 'Não encontrei o jogo automaticamente. Selecione a pasta "Fate EXTRA Record Demo".' Yellow
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Selecione a pasta do jogo (a que contém Record.exe)'
    if ($dlg.ShowDialog() -eq 'OK' -and (Jogo-Valido $dlg.SelectedPath)) { $pasta = $dlg.SelectedPath }
}
if (-not $pasta) {
    Escrever 'Pasta do jogo inválida. Nada foi instalado.' Red
    exit 1
}

# 3) Avisa se o jogo está aberto
if (Get-Process | Where-Object { $_.ProcessName -like 'Record*' }) {
    Escrever 'O jogo está aberto. Feche-o e execute o instalador de novo.' Red
    exit 1
}

# 4) Instala
$mods = Join-Path $pasta 'Record\Content\Paks\~mods'
New-Item -ItemType Directory -Force $mods | Out-Null
Copy-Item $origem (Join-Path $mods $nomePak) -Force
Escrever "Instalado em: $mods" Green
Escrever ''
Escrever 'Pronto! Abra o jogo normalmente pela Steam.' Green
Escrever 'Para desinstalar, execute desinstalar.bat.'
