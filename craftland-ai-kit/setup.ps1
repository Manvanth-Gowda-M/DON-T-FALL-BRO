<#
.SYNOPSIS
  Craftland AI Kit setup. Connects Kiro CLI and Google Antigravity to the
  Craftland Studio project this kit folder is copied into.

.DESCRIPTION
  1. Finds the project root (the folder above this kit that contains main.gproj).
  2. Installs the craftland-ai-engineer skill into .agents\skills (Antigravity)
     and .kiro\skills (Kiro).
  3. Installs Kiro steering (.kiro\steering\craftland.md).
  4. Adds/updates the craftland-ai-engineer section in AGENTS.md
     (other sections, including Craftland Studio's own, are left alone).
  5. Copies the Craftland Studio MCP URL from .vscode\mcp.json into
     .kiro\settings\mcp.json and ~\.gemini\antigravity\mcp_config.json.
  6. Tests the MCP connection.

  Safe to run many times. Run it again after switching projects in
  Craftland Studio, or if your PC's IP address changes.

.PARAMETER SkipAntigravity  Do not touch the Antigravity global MCP config.
.PARAMETER SkipTest         Do not test the MCP connection.
#>
param(
    [switch]$SkipAntigravity,
    [switch]$SkipTest
)

$ErrorActionPreference = 'Stop'
$KitDir     = $PSScriptRoot
$ServerName = 'craftland-studio'
$Utf8NoBom  = New-Object System.Text.UTF8Encoding($false)

function Write-Step($m) { Write-Host "==> $m" -ForegroundColor Cyan }
function Write-Ok($m)   { Write-Host "    OK  $m" -ForegroundColor Green }
function Write-Bad($m)  { Write-Host "    !!  $m" -ForegroundColor Yellow }

function Read-Json($path) {
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    $raw = [IO.File]::ReadAllText($path)
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    return $raw | ConvertFrom-Json
}
function Save-Text($path, $text) {
    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [IO.File]::WriteAllText($path, $text, $Utf8NoBom)
}
function Save-Json($path, $obj) { Save-Text $path ($obj | ConvertTo-Json -Depth 20) }
function Set-Prop($obj, $name, $value) {
    if ($obj.PSObject.Properties[$name]) { $obj.$name = $value }
    else { $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value }
}

try {
# ---------------------------------------------------------------------------
# 1. Find project root
# ---------------------------------------------------------------------------
Write-Step 'Finding Craftland project'
$ProjectRoot = $null
$dir = Split-Path -Parent $KitDir
while ($dir) {
    if (Test-Path -LiteralPath (Join-Path $dir 'main.gproj')) { $ProjectRoot = $dir; break }
    $parent = Split-Path -Parent $dir
    if ($parent -eq $dir) { break }
    $dir = $parent
}
if (-not $ProjectRoot) {
    throw "No main.gproj found above $KitDir. Copy the craftland-ai-kit folder INTO your Craftland project folder (next to main.gproj) and run it again."
}
Write-Ok $ProjectRoot

# ---------------------------------------------------------------------------
# 2. Install skill for Antigravity and Kiro
# ---------------------------------------------------------------------------
Write-Step 'Installing craftland-ai-engineer skill'
$skillSrc = Join-Path $KitDir 'skill\craftland-ai-engineer'
if (-not (Test-Path -LiteralPath (Join-Path $skillSrc 'SKILL.md'))) { throw "Skill missing: $skillSrc\SKILL.md" }
foreach ($rel in '.agents\skills\craftland-ai-engineer', '.kiro\skills\craftland-ai-engineer') {
    $dest = Join-Path $ProjectRoot $rel
    robocopy $skillSrc $dest /MIR /NJH /NJS /NFL /NDL /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "Copy failed for $rel (robocopy exit $LASTEXITCODE)" }
    Write-Ok $rel
}

# ---------------------------------------------------------------------------
# 3. Kiro steering (fill in this PC's compiler path)
# ---------------------------------------------------------------------------
Write-Step 'Installing Kiro steering'
$fcRelease = Join-Path $env:LOCALAPPDATA 'Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release'
$fccompile = Join-Path $fcRelease 'fccompile.exe'
if (Test-Path -LiteralPath $fccompile) { Write-Ok "compiler: $fccompile" }
else { Write-Bad "fccompile.exe not found at $fccompile (is Craftland Studio installed?)" }
$steering = [IO.File]::ReadAllText((Join-Path $KitDir 'files\kiro-steering.md'))
$steering = $steering.Replace('{{FC_RELEASE_DIR}}', $fcRelease).Replace('{{FCCOMPILE}}', $fccompile)
Save-Text (Join-Path $ProjectRoot '.kiro\steering\craftland.md') $steering
Write-Ok '.kiro\steering\craftland.md'

# ---------------------------------------------------------------------------
# 4. AGENTS.md section (replace our block only)
# ---------------------------------------------------------------------------
Write-Step 'Updating AGENTS.md'
$agentsPath = Join-Path $ProjectRoot 'AGENTS.md'
$section = [IO.File]::ReadAllText((Join-Path $KitDir 'files\agents-md-section.md')).Trim()
$agents = if (Test-Path -LiteralPath $agentsPath) { [IO.File]::ReadAllText($agentsPath) } else { '' }
$pattern = '(?s)<!-- BEGIN craftland-ai-engineer -->.*?<!-- END craftland-ai-engineer -->'
if ($agents -match $pattern) {
    $newAgents = [regex]::Replace($agents, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $section })
} else {
    $newAgents = $agents.TrimEnd() + $(if ($agents.Trim()) { "`n`n" } else { '' }) + $section + "`n"
}
if ($newAgents -ne $agents) { Save-Text $agentsPath $newAgents; Write-Ok 'section written' }
else { Write-Ok 'already up to date' }

# ---------------------------------------------------------------------------
# 5. MCP URL -> Kiro + Antigravity
# ---------------------------------------------------------------------------
Write-Step 'Reading Craftland Studio MCP URL'
$url = $null
foreach ($cand in @(@('.vscode\mcp.json', 'servers'), @('.cursor\mcp.json', 'mcpServers'))) {
    $j = Read-Json (Join-Path $ProjectRoot $cand[0])
    if ($j -and $j.($cand[1])) {
        $e = $j.($cand[1]).PSObject.Properties | Where-Object { $_.Name -match 'craftland' } | Select-Object -First 1
        if ($e -and $e.Value.url) { $url = $e.Value.url; $src = $cand[0]; break }
    }
}
if (-not $url) {
    Write-Bad 'No MCP URL found in .vscode\mcp.json. Open this project once in Craftland Studio (it creates that file), then run SETUP again.'
} elseif ($url -notmatch '^https?://[^\s"]+/mcp$') {
    Write-Bad "Unexpected MCP URL format, skipping: $url"
    $url = $null
} else {
    Write-Ok "$url  (from $src)"

    Write-Step 'Connecting Kiro (project config)'
    $kiroPath = Join-Path $ProjectRoot '.kiro\settings\mcp.json'
    $kiro = Read-Json $kiroPath
    if (-not $kiro) { $kiro = [pscustomobject]@{} }
    if (-not $kiro.PSObject.Properties['mcpServers']) { Set-Prop $kiro 'mcpServers' ([pscustomobject]@{}) }
    $cur = $kiro.mcpServers.PSObject.Properties[$ServerName]
    if ($cur -and $cur.Value.url -eq $url) { Write-Ok 'already up to date' }
    else {
        Set-Prop $kiro.mcpServers $ServerName ([pscustomobject]@{ type = 'http'; url = $url })
        Save-Json $kiroPath $kiro
        Write-Ok '.kiro\settings\mcp.json'
    }

    if (-not $SkipAntigravity) {
        Write-Step 'Connecting Antigravity (global config, points at the last project you ran SETUP in)'
        $agPath = Join-Path $env:USERPROFILE '.gemini\antigravity\mcp_config.json'
        if (-not (Test-Path -LiteralPath (Split-Path -Parent $agPath))) {
            Write-Bad 'Antigravity not found (~\.gemini\antigravity). Skipping.'
        } else {
            $ag = Read-Json $agPath
            if (-not $ag) { $ag = [pscustomobject]@{} }
            if (-not $ag.PSObject.Properties['mcpServers']) { Set-Prop $ag 'mcpServers' ([pscustomobject]@{}) }
            $cur = $ag.mcpServers.PSObject.Properties[$ServerName]
            if ($cur -and $cur.Value.serverUrl -eq $url) { Write-Ok 'already up to date' }
            else {
                if (Test-Path -LiteralPath $agPath) {
                    $backup = "$agPath.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
                    Copy-Item -LiteralPath $agPath -Destination $backup
                    Write-Ok "backup: $backup"
                }
                Set-Prop $ag.mcpServers $ServerName ([pscustomobject]@{ serverUrl = $url })
                Save-Json $agPath $ag
                Write-Ok $agPath
            }
        }
    }
}

# ---------------------------------------------------------------------------
# 6. Test connection
# ---------------------------------------------------------------------------
$connected = $false
if ($url -and -not $SkipTest) {
    Write-Step 'Testing connection to Craftland Studio (can take ~10 s)'
    Add-Type -AssemblyName System.Net.Http
    $client = New-Object System.Net.Http.HttpClient
    $client.Timeout = [TimeSpan]::FromSeconds(30)
    try {
        $body = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"craftland-ai-kit","version":"1.0"}}}'
        $req = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Post, $url)
        $req.Content = New-Object System.Net.Http.StringContent($body, [Text.Encoding]::UTF8, 'application/json')
        $req.Headers.Accept.ParseAdd('application/json')
        $req.Headers.Accept.ParseAdd('text/event-stream')
        $resp = $client.SendAsync($req, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
        if ($resp.IsSuccessStatusCode) {
            $reader = New-Object IO.StreamReader($resp.Content.ReadAsStreamAsync().GetAwaiter().GetResult())
            $name = $null
            for ($i = 0; $i -lt 20 -and -not $reader.EndOfStream; $i++) {
                $line = $reader.ReadLine()
                if ($line -match '"serverInfo"\s*:\s*\{\s*"name"\s*:\s*"([^"]+)"') { $name = $Matches[1]; break }
            }
            $reader.Dispose()
            $connected = $true
            Write-Ok "Craftland Studio answered$(if ($name) { " ($name)" })"
        } else {
            Write-Bad "HTTP $([int]$resp.StatusCode). Is this project open in Craftland Studio?"
        }
    } catch {
        Write-Bad "Cannot reach Craftland Studio: $($_.Exception.GetBaseException().Message)"
        Write-Bad 'Open this project in Craftland Studio, then run SETUP again.'
    } finally { $client.Dispose() }
}

Write-Host ''
if ($connected) {
    Write-Host 'READY. Now start your AI in this project folder:' -ForegroundColor Green
} elseif ($SkipTest -and $url) {
    Write-Host 'Files installed (connection test skipped).' -ForegroundColor Green
} else {
    Write-Host 'Files installed. Editor connection NOT confirmed yet (see messages above).' -ForegroundColor Yellow
}
Write-Host "  Kiro CLI   : open a terminal in `"$ProjectRoot`" and run  kiro-cli chat"
Write-Host '  Antigravity: open this project folder, then restart Antigravity (or refresh MCP servers)'
}
catch {
    Write-Host ''
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
