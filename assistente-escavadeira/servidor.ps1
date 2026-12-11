# =============================================================
#  Assistente Escavadeira - SERVIDOR (Windows PowerShell 5.1+)
#  Nao precisa de Python nem de nada instalado: roda nativo.
#  Sobe em http://localhost:5000 e fica ouvindo os pedidos do
#  painel web e do plugin do Roblox Studio / addon do Blender.
# =============================================================
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$PORT = 5000
$ROOT = $PSScriptRoot

# ---------- estado ----------
$script:RobloxLast = [datetime]::MinValue
$script:BlenderLast = [datetime]::MinValue
$script:Log = New-Object System.Collections.ArrayList
$script:QueueR = New-Object System.Collections.ArrayList
$script:QueueB = New-Object System.Collections.ArrayList
$script:Jogo = $false

function Add-Log([string]$msg, [string]$tipo = 'info') {
    $item = [pscustomobject][ordered]@{ t = (Get-Date -Format 'HH:mm:ss'); msg = $msg; tipo = $tipo }
    [void]$script:Log.Add($item)
    while ($script:Log.Count -gt 200) { $script:Log.RemoveAt(0) }
    $color = 'Gray'
    if ($tipo -eq 'ok') { $color = 'Green' }
    elseif ($tipo -eq 'cmd') { $color = 'Yellow' }
    elseif ($tipo -eq 'erro') { $color = 'Red' }
    Write-Host ('[{0}] {1}' -f $item.t, $msg) -ForegroundColor $color
}

function JBool($b) { if ($b) { return 'true' } else { return 'false' } }

function Join-JsonArray($items) {
    $parts = @()
    foreach ($i in $items) { $parts += ($i | ConvertTo-Json -Compress -Depth 6) }
    return '[' + ($parts -join ',') + ']'
}

# ---------- interpreta o pedido em texto ----------
function Get-Comandos([string]$texto) {
    $t = $texto.ToLower()
    $cmds = New-Object System.Collections.ArrayList

    if ($t -match 'escavadeira|maquina|m\u00e1quina') {
        $cor = 'amarelo'
        if ($t -match 'azul') { $cor = 'azul' }
        elseif ($t -match 'vermelh') { $cor = 'vermelho' }
        elseif ($t -match 'verde') { $cor = 'verde' }
        elseif ($t -match 'laranja') { $cor = 'laranja' }
        [void]$cmds.Add(@{ acao = 'criar_escavadeira'; cor = $cor })
    }
    if ($t -match 'terreno|terra|mapa|mundo') { [void]$cmds.Add(@{ acao = 'criar_terreno' }) }
    if ($t -match 'caminhao|caminh\u00e3o|cacamba|ca\u00e7amba') { [void]$cmds.Add(@{ acao = 'criar_caminhao' }) }
    if ($t -match 'blender|modelo') { [void]$cmds.Add(@{ acao = 'criar_modelo_blender' }) }

    if ($t -match 'jogo completo|jogo todo|completo') {
        $cmds.Clear()
        [void]$cmds.Add(@{ acao = 'criar_terreno' })
        [void]$cmds.Add(@{ acao = 'criar_escavadeira'; cor = 'amarelo' })
        [void]$cmds.Add(@{ acao = 'criar_caminhao' })
        [void]$cmds.Add(@{ acao = 'criar_cenario' })
        [void]$cmds.Add(@{ acao = 'ativar_sistema_escavacao' })
    }
    if ($cmds.Count -eq 0) { [void]$cmds.Add(@{ acao = 'criar_escavadeira'; cor = 'amarelo' }) }
    return , $cmds
}

# ---------- resposta HTTP ----------
function Send-Bytes($stream, [int]$status, [string]$ctype, [byte[]]$body) {
    $reason = 'OK'
    if ($status -eq 400) { $reason = 'Bad Request' }
    elseif ($status -eq 404) { $reason = 'Not Found' }
    elseif ($status -eq 204) { $reason = 'No Content' }
    if ($null -eq $body) { $body = [byte[]]@() }
    $head = "HTTP/1.1 $status $reason`r`nContent-Type: $ctype`r`nContent-Length: $($body.Length)`r`nConnection: close`r`nCache-Control: no-store`r`n`r`n"
    $hb = [System.Text.Encoding]::ASCII.GetBytes($head)
    $stream.Write($hb, 0, $hb.Length)
    if ($body.Length -gt 0) { $stream.Write($body, 0, $body.Length) }
    $stream.Flush()
}

function Send-Json($stream, [string]$json, [int]$status = 200) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    Send-Bytes $stream $status 'application/json; charset=utf-8' $bytes
}

# ---------- atende uma conexao ----------
function Handle-Client($client) {
    $stream = $client.GetStream()
    $stream.ReadTimeout = 10000
    try {
        # le os headers ate \r\n\r\n
        $ms = New-Object System.IO.MemoryStream
        $headerDone = $false
        while (-not $headerDone) {
            $b = $stream.ReadByte()
            if ($b -lt 0) { return }
            $ms.WriteByte([byte]$b)
            if ($b -eq 10) {
                $arr = $ms.ToArray()
                $n = $arr.Length
                if ($n -ge 4 -and $arr[$n - 4] -eq 13 -and $arr[$n - 3] -eq 10 -and $arr[$n - 2] -eq 13 -and $arr[$n - 1] -eq 10) {
                    $headerDone = $true
                }
            }
        }
        $headerText = [System.Text.Encoding]::ASCII.GetString($ms.ToArray())
        $lines = $headerText -split "`r`n"
        $reqLine = $lines[0] -split ' '
        if ($reqLine.Count -lt 2) { return }
        $method = $reqLine[0]
        $path = ($reqLine[1] -split '\?')[0]

        $contentLen = 0
        foreach ($ln in $lines) {
            if ($ln -match '^Content-Length:\s*(\d+)') { $contentLen = [int]$Matches[1] }
        }
        $body = [byte[]]@()
        if ($contentLen -gt 0) {
            $body = New-Object byte[] $contentLen
            $read = 0
            while ($read -lt $contentLen) {
                $k = $stream.Read($body, $read, $contentLen - $read)
                if ($k -le 0) { break }
                $read += $k
            }
        }

        if ($method -eq 'GET') {
            if ($path -eq '/' -or $path -eq '/index.html') {
                $file = Join-Path $ROOT 'static\index.html'
                $bytes = [System.IO.File]::ReadAllBytes($file)
                Send-Bytes $stream 200 'text/html; charset=utf-8' $bytes
            }
            elseif ($path -eq '/api/status') {
                $now = Get-Date
                $rbOn = ($now - $script:RobloxLast).TotalSeconds -lt 8
                $blOn = ($now - $script:BlenderLast).TotalSeconds -lt 8
                $recent = @($script:Log | Select-Object -Last 60)
                $json = '{"roblox_online":' + (JBool $rbOn) +
                        ',"blender_online":' + (JBool $blOn) +
                        ',"jogo_criado":' + (JBool $script:Jogo) +
                        ',"log":' + (Join-JsonArray $recent) +
                        ',"fila_roblox":' + $script:QueueR.Count +
                        ',"fila_blender":' + $script:QueueB.Count + '}'
                Send-Json $stream $json
            }
            elseif ($path -eq '/api/roblox/poll') {
                $script:RobloxLast = Get-Date
                $cmds = @($script:QueueR)
                $script:QueueR.Clear()
                $parts = @()
                foreach ($c in $cmds) { $parts += ($c | ConvertTo-Json -Compress -Depth 4) }
                Send-Json $stream ('{"comandos":[' + ($parts -join ',') + ']}')
            }
            elseif ($path -eq '/api/blender/poll') {
                $script:BlenderLast = Get-Date
                $cmds = @($script:QueueB)
                $script:QueueB.Clear()
                $parts = @()
                foreach ($c in $cmds) { $parts += ($c | ConvertTo-Json -Compress -Depth 4) }
                Send-Json $stream ('{"comandos":[' + ($parts -join ',') + ']}')
            }
            else {
                Send-Bytes $stream 404 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('404'))
            }
        }
        elseif ($method -eq 'POST') {
            $jsonText = ''
            if ($body.Length -gt 0) { $jsonText = [System.Text.Encoding]::UTF8.GetString($body) }
            $data = $null
            if ($jsonText) { try { $data = $jsonText | ConvertFrom-Json } catch { $data = $null } }

            if ($path -eq '/api/comando') {
                $texto = ''
                if ($data -and $data.PSObject.Properties['texto']) { $texto = ([string]$data.texto).Trim() }
                if (-not $texto) { Send-Json $stream '{"ok":false,"erro":"texto vazio"}' 400; return }
                Add-Log ("Voce pediu: " + $texto)
                $cmds = Get-Comandos $texto
                $parts = @()
                foreach ($c in $cmds) {
                    $parts += ($c | ConvertTo-Json -Compress -Depth 4)
                    if ($c.acao -eq 'criar_modelo_blender') {
                        [void]$script:QueueB.Add($c)
                        Add-Log ('Comando enviado -> BLENDER: ' + $c.acao) 'cmd'
                    }
                    else {
                        [void]$script:QueueR.Add($c)
                        Add-Log ('Comando enviado -> ROBLOX: ' + $c.acao) 'cmd'
                    }
                }
                $script:Jogo = $true
                Send-Json $stream ('{"ok":true,"comandos":[' + ($parts -join ',') + ']}')
            }
            elseif ($path -eq '/api/roblox/ack') {
                $msg = 'ok'
                if ($data -and $data.PSObject.Properties['msg']) { $msg = [string]$data.msg }
                Add-Log ('Roblox Studio: ' + $msg) 'ok'
                Send-Json $stream '{"ok":true}'
            }
            elseif ($path -eq '/api/blender/ack') {
                $msg = 'ok'
                if ($data -and $data.PSObject.Properties['msg']) { $msg = [string]$data.msg }
                Add-Log ('Blender: ' + $msg) 'ok'
                Send-Json $stream '{"ok":true}'
            }
            elseif ($path -eq '/api/log') {
                $msg = ''
                $tipo = 'info'
                if ($data -and $data.PSObject.Properties['msg']) { $msg = [string]$data.msg }
                if ($data -and $data.PSObject.Properties['tipo']) { $tipo = [string]$data.tipo }
                Add-Log $msg $tipo
                Send-Json $stream '{"ok":true}'
            }
            else {
                Send-Json $stream '{"ok":false}' 404
            }
        }
        else {
            Send-Bytes $stream 404 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('404'))
        }
    }
    catch {
        # cliente desconectou no meio - ignora
    }
    finally {
        try { $stream.Close() } catch { }
        try { $client.Close() } catch { }
    }
}

# ---------- main ----------
$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $PORT)
try {
    $listener.Start()
}
catch {
    Write-Host ''
    Write-Host '  A porta 5000 ja esta em uso - o assistente ja deve estar rodando!' -ForegroundColor Yellow
    Write-Host '  Abra http://localhost:5000 no navegador.' -ForegroundColor Yellow
    Start-Sleep 6
    exit 1
}

try { $Host.UI.RawUI.WindowTitle = 'Assistente Escavadeira - ONLINE (deixe esta janela aberta)' } catch { }

Write-Host ''
Write-Host '  ============================================' -ForegroundColor Yellow
Write-Host '    ASSISTENTE ESCAVADEIRA - ONLINE' -ForegroundColor Yellow
Write-Host '  ============================================' -ForegroundColor Yellow
Write-Host ''
Add-Log 'Assistente Escavadeira iniciado!' 'ok'
Add-Log ("Painel: http://localhost:" + $PORT) 'ok'
Add-Log 'Abra o Roblox Studio e clique no botao ASSISTENTE (barra de plugins)' 'info'
Add-Log 'Depois clique em CRIAR JOGO COMPLETO no painel!' 'info'
Write-Host ''
Write-Host '  Nao feche esta janela enquanto usar o assistente.' -ForegroundColor DarkGray
Write-Host ''

while ($true) {
    $client = $listener.AcceptTcpClient()
    try { Handle-Client $client } catch { } finally { try { $client.Close() } catch { } }
}
