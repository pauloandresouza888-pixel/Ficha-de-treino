# =============================================================
#  Instalador do Assistente Escavadeira (Windows)
#  Instala o app, o plugin do Roblox, o addon do Blender,
#  cria o icone na Area de Trabalho e abre o assistente.
#  Nao precisa de Python nem de nada extra.
# =============================================================
$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$src = $PSScriptRoot
$dest = Join-Path $env:LOCALAPPDATA 'AssistenteEscavadeira'

Write-Host ''
Write-Host '  ============================================' -ForegroundColor Yellow
Write-Host '    INSTALANDO O ASSISTENTE ESCAVADEIRA' -ForegroundColor Yellow
Write-Host '  ============================================' -ForegroundColor Yellow
Write-Host ''

# 1) ja esta rodando? (reinstalacao)
$jaRodando = $false
try {
    $tc = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 5000)
    $tc.Close()
    $jaRodando = $true
} catch { $jaRodando = $false }

# 2) copia os arquivos do app para LOCALAPPDATA
$mesmaPasta = ($src.TrimEnd('\') -ieq $dest.TrimEnd('\'))
if (-not $mesmaPasta) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($item in @('servidor.ps1', 'instalar.ps1', 'INSTALAR.bat', 'iniciar.bat', 'README.md', 'static', 'roblox', 'blender', 'server.py')) {
        $p = Join-Path $src $item
        if (Test-Path $p) { Copy-Item $p $dest -Recurse -Force }
    }
    Write-Host '  [OK] App instalado em: ' -NoNewline -ForegroundColor Green
    Write-Host $dest
}
else {
    Write-Host '  [OK] App ja esta na pasta de instalacao.' -ForegroundColor Green
}

# 3) plugin do Roblox Studio
$docs = [Environment]::GetFolderPath('MyDocuments')
$plug = Join-Path $docs 'Roblox\Plugins'
$pluginOk = $false
try {
    New-Item -ItemType Directory -Force -Path $plug | Out-Null
    Copy-Item (Join-Path $dest 'roblox\*.lua') $plug -Force
    if (Test-Path (Join-Path $plug 'Plugin.lua')) { $pluginOk = $true }
} catch { $pluginOk = $false }
if ($pluginOk) {
    Write-Host ('  [OK] Plugin instalado no Roblox Studio (' + $plug + ')') -ForegroundColor Green
}
else {
    Write-Host '  [!!] Nao consegui copiar para Documentos\Roblox\Plugins -' -ForegroundColor Red
    Write-Host '       copie manualmente os 2 arquivos da pasta "roblox".' -ForegroundColor Red
}

# 4) addon do Blender (best effort - se o Blender estiver instalado)
$blenderMsg = '  [--] Blender nao encontrado (instale e rode INSTALAR.bat de novo)'
$roots = @()
if ($env:ProgramFiles) { $roots += (Join-Path $env:ProgramFiles 'Blender Foundation') }
${pf86} = ${env:ProgramFiles(x86)}
if (${pf86}) { $roots += (Join-Path ${pf86} 'Blender Foundation') }
foreach ($root in $roots) {
    if (Test-Path $root) {
        $bdir = Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
        if ($bdir) {
            $verDir = Get-ChildItem $bdir.FullName -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match '^\d+\.\d+$' } | Sort-Object Name -Descending | Select-Object -First 1
            if ($verDir) {
                $addons = Join-Path $verDir.FullName 'scripts\addons'
                try {
                    New-Item -ItemType Directory -Force -Path $addons | Out-Null
                    Copy-Item (Join-Path $dest 'blender\assistente_blender.py') $addons -Force
                    $blenderMsg = '  [OK] Addon instalado no Blender (' + $addons + ')'
                    $exe = Join-Path $bdir.FullName 'blender.exe'
                    if (Test-Path $exe) {
                        try {
                            $p = Start-Process -FilePath $exe `
                                -ArgumentList '--background', '--python-expr', "import addon_utils; addon_utils.enable('assistente_blender')" `
                                -WindowStyle Hidden -PassThru -Wait
                            if ($p.ExitCode -eq 0) { $blenderMsg = '  [OK] Addon instalado e ATIVADO no Blender' }
                        } catch { }
                    }
                } catch {
                    $blenderMsg = '  [!!] Erro ao instalar addon do Blender: ' + $_.Exception.Message
                }
            }
        }
    }
}
Write-Host $blenderMsg

# 5) icone na Area de Trabalho
$desktop = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desktop 'Assistente Escavadeira.lnk'
$serverFile = Join-Path $dest 'servidor.ps1'
try {
    $ws = New-Object -ComObject WScript.Shell
    $lnk = $ws.CreateShortcut($lnkPath)
    $lnk.TargetPath = 'powershell.exe'
    $lnk.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $serverFile + '"'
    $lnk.WorkingDirectory = $dest
    $lnk.Description = 'Assistente que cria jogos de escavadeira no Roblox Studio e modelos no Blender'
    $lnk.Save()
    Write-Host ('  [OK] Icone criado na Area de Trabalho: ' + $lnkPath) -ForegroundColor Green
}
catch {
    Write-Host ('  [!!] Nao criei o icone: ' + $_.Exception.Message) -ForegroundColor Yellow
    Write-Host ('       Abra com: ' + $serverFile) -ForegroundColor Yellow
}

Write-Host ''
Write-Host '  --------------------------------------------' -ForegroundColor DarkGray

# 6) abre o assistente
if ($jaRodando) {
    Write-Host '  O assistente ja estava rodando - abrindo o painel...' -ForegroundColor Cyan
    Start-Process 'http://localhost:5000'
}
else {
    Write-Host '  Abrindo o assistente agora...' -ForegroundColor Cyan
    Start-Process -FilePath 'powershell.exe' `
        -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $serverFile + '"') `
        -WorkingDirectory $dest
    Start-Sleep 2
    Start-Process 'http://localhost:5000'
    Write-Host ''
    Write-Host '  INSTALADO! Proximos passos:' -ForegroundColor Green
    Write-Host '   1. Abra o Roblox Studio' -ForegroundColor White
    Write-Host '   2. Clique no botao ASSISTENTE na barra de plugins' -ForegroundColor White
    Write-Host '   3. Volte ao painel e clique em CRIAR JOGO COMPLETO' -ForegroundColor White
}
Write-Host ''
