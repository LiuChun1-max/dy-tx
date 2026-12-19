[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Prompt,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_-]*$')][string]$Project
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$dir = Join-Path $root "stickers\$Project"
$null = New-Item -ItemType Directory -Force -Path $dir
$key = Get-Content -LiteralPath (Join-Path $root '.private\image-api.dpapi') | ConvertTo-SecureString
$body = @{ model='gpt-image-2.5'; prompt=$Prompt; n=1 } | ConvertTo-Json -Compress
$endpoint = 'https://api.kbsfdxc.net/v1/images/generations'
try {
    $headers = @{Authorization='Bearer ' + ([pscredential]::new('api',$key)).GetNetworkCredential().Password}
    $result = Invoke-RestMethod -Method Post -Uri $endpoint -Headers $headers -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body)) -MaximumRedirection 0 -TimeoutSec 300
} catch {
    $status = $_.Exception.Response.StatusCode
    throw "生图请求未完成（HTTP $status），请核实服务状态和请求结果后再重试。"
} finally {
    $headers = $null
    $key.Dispose()
}
Add-Type -AssemblyName System.Drawing
$stream = New-Object IO.MemoryStream
try {
    $item = @($result.data)[0]
    if ($item.b64_json) {
        $bytes = [Convert]::FromBase64String(($item.b64_json -replace '^data:image/[^;]+;base64,',''))
    } elseif ($item.url -and ([uri]$item.url).Scheme -eq 'https') {
        # Download the result without forwarding the generation credential.
        $client = New-Object Net.WebClient
        try { $bytes = $client.DownloadData($item.url) } catch { throw '下载生成结果失败。' } finally { $client.Dispose() }
    } else { throw '未收到图片数据或 HTTPS 图片地址。' }
    $stream.Write($bytes,0,$bytes.Length)
    $stream.Position=0
    $image = [Drawing.Image]::FromStream($stream)
    $name = 'sticker-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.png'
    try { $image.Save((Join-Path $dir $name),[Drawing.Imaging.ImageFormat]::Png) } finally { $image.Dispose() }
} finally { $stream.Dispose() }
$cards = Get-ChildItem -LiteralPath $dir -File -Filter '*.png' | Sort-Object Name | ForEach-Object {
    $src = [uri]::EscapeDataString($_.Name)
    "<a href='$src'><img src='$src' alt='表情包'></a>"
}
$page = @"
<!doctype html><html lang='zh-CN'><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'>
<link rel="icon" href="data:,"><title>$Project · 表情包预览</title><style>body{max-width:1050px;margin:5vh auto;padding:0 4%;font:16px system-ui;background:#f3f5fa;color:#192439}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(220px,100%),1fr));gap:18px}a{border-radius:16px;background:white;overflow:hidden}img{width:100%;display:block;max-height:70vh;object-fit:contain}</style>
<h1>$Project</h1><p>本地预览 · 点击查看原图</p><main>$($cards -join "`n")</main></html>
"@
$path = Join-Path $dir 'index.html'
Set-Content -LiteralPath $path -Value $page -Encoding UTF8
$path

