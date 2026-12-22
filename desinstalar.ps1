$ErrorActionPreference = 'Stop'
$nomePak = 'pakchunk99-PTBR_P.pak'
$nomeJogo = 'Fate EXTRA Record Demo'

function Jogo-Valido($p) {
    return ($p -and (Test-Path (Join-Path $p 'Record.exe')) -and (Test-Path (Join-Path $p 'Record\Content\Paks')))
}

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
$candidatos = @((Split-Path $PSScriptRoot -Parent), $PSScriptRoot)
foreach ($b in $bibliotecas) { $candidatos += (Join-Path $b "steamapps\common\$nomeJogo") }

$pasta = $null
foreach ($c in $candidatos) { if (Jogo-Valido $c) { $pasta = $c; break } }
if (-not $pasta) {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Selecione a pasta do jogo (a que contém Record.exe)'
    if ($dlg.ShowDialog() -eq 'OK' -and (Jogo-Valido $dlg.SelectedPath)) { $pasta = $dlg.SelectedPath }
}
if (-not $pasta) { Write-Host 'Pasta do jogo não encontrada. Nada foi removido.' -ForegroundColor Red; exit 1 }

if (Get-Process | Where-Object { $_.ProcessName -like 'Record*' }) {
    Write-Host 'O jogo está aberto. Feche-o e execute de novo.' -ForegroundColor Red
    exit 1
}

$alvo = Join-Path $pasta "Record\Content\Paks\~mods\$nomePak"
if (Test-Path $alvo) {
    Remove-Item $alvo -Force
    Write-Host 'Tradução removida. O jogo voltou ao inglês.' -ForegroundColor Green
} else {
    Write-Host 'A tradução não estava instalada.' -ForegroundColor Yellow
}
