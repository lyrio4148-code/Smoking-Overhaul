<#
.SYNOPSIS
  Universal installer for Sherex Smoking Overhaul (GTA VI / VISE 1.2.5+).
  Works on ALL GTA VI PC ports: Sherex Native, Clancy Native, Sherex Classic, Vodka, VIctory, LARP, and generic VISE setups.
#>
param(
    [string]$TargetDir = '',
    [ValidateSet('', 'install', 'uninstall')]
    [string]$Action = ''
)

$ErrorActionPreference = 'Stop'
$isPt = (Get-UICulture).Name -like 'pt*'

function Msg($pt, $en) { if ($isPt) { return $pt } else { return $en } }

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$srcScript = Join-Path $root 'scripts\cigarro.luau'
if (-not (Test-Path $srcScript)) {
    $srcScript = Join-Path $here 'scripts\cigarro.luau'
}
if (-not (Test-Path $srcScript)) {
    Write-Host (Msg 'ERRO: scripts\cigarro.luau nao encontrado ao lado do instalador.' 'ERROR: scripts\cigarro.luau not found next to the installer.') -ForegroundColor Red
    exit 1
}

function Test-PortFolder([string]$dir) {
    if (-not $dir -or -not (Test-Path $dir)) { return $null }
    $hasClancy  = (Test-Path (Join-Path $dir 'clancy-game.exe')) -or (Test-Path (Join-Path $dir 'clancy-native.exe')) -or (Test-Path (Join-Path $dir 'clancy_native.dll'))
    $hasModVise = (Test-Path (Join-Path $dir 'mods\vise\vise_core.dll')) -or (Test-Path (Join-Path $dir 'mods\vise\vise.ini'))
    $hasSherex  = (Test-Path (Join-Path $dir 'sherex-launcher.exe'))
    $hasVodka   = (Test-Path (Join-Path $dir 'vodka.exe')) -or (Test-Path (Join-Path $dir 'vodka-nvidia.exe')) -or (Test-Path (Join-Path $dir 'larp.exe')) -or (Test-Path (Join-Path $dir 'victory.exe'))
    $hasRootVise = (Test-Path (Join-Path $dir 'vise_core.dll')) -or (Test-Path (Join-Path $dir 'vise.ini'))
    $hasLafyVise = (Test-Path (Join-Path $dir 'lafy\vise_core.dll'))

    if ($hasClancy -or $hasModVise) {
        $label = if ($hasSherex) { 'Sherex Native (Clancy)' } else { 'Clancy Native' }
        return @{ Kind = 'native'; Label = $label; HasSherex = $hasSherex; HasVise = ($hasModVise -or $hasRootVise -or $hasLafyVise) }
    }
    if ($hasVodka -or $hasSherex) {
        $label = if ($hasSherex) { 'Sherex Classic (Vodka)' } else { 'Vodka / LARP / VIctory' }
        return @{ Kind = 'classic'; Label = $label; HasSherex = $hasSherex; HasVise = ($hasRootVise -or $hasLafyVise) }
    }
    if ($hasRootVise -or (Test-Path (Join-Path $dir 'scripts'))) {
        return @{ Kind = 'vise'; Label = 'VISE'; HasSherex = $false; HasVise = $hasRootVise }
    }
    return $null
}

function Get-ScriptsDirFromIni([string]$viseRoot) {
    $ini = Join-Path $viseRoot 'vise.ini'
    if (Test-Path $ini) {
        foreach ($line in (Get-Content -LiteralPath $ini -Encoding UTF8 -ErrorAction SilentlyContinue)) {
            if ($line -match '^\s*scripts_dir\s*=\s*(.+?)\s*$') {
                $val = $Matches[1].Trim().Trim('"').Trim("'")
                if ($val -and ($val -notmatch '\.\.')) {
                    if ([System.IO.Path]::IsPathRooted($val)) { return $val }
                    return (Join-Path $viseRoot ($val -replace '/', '\'))
                }
            }
        }
    }
    return (Join-Path $viseRoot 'scripts')
}

function Ensure-ViseIni([string]$viseRoot) {
    $ini = Join-Path $viseRoot 'vise.ini'
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    if (-not (Test-Path $ini)) {
        $content = "[vise]`r`nenable_luau_watch = true`r`n`r`n[luau]`r`nmax_scripts = 128`r`nmax_source_bytes = 262144`r`n"
        [System.IO.File]::WriteAllText($ini, $content, $utf8NoBom)
        return 'created'
    }
    $raw = [System.IO.File]::ReadAllText($ini, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
    $lines = [System.Collections.Generic.List[string]]::new()
    foreach ($l in ($raw -split "`r?`n")) { $lines.Add($l) }

    $changed = $false
    $foundWatch = $false
    $hasLuauSection = $false
    $inLuau = $false
    $foundMaxBytes = $false
    $foundMaxScripts = $false
    $luauInsertAt = -1

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $t = $lines[$i].Trim()
        if ($t -match '^\[(.+)\]$') {
            if ($inLuau) { $luauInsertAt = $i }
            $inLuau = ($Matches[1].Trim().ToLowerInvariant() -eq 'luau')
            if ($inLuau) { $hasLuauSection = $true }
            continue
        }
        if ($t -match '^enable_luau_watch\s*=\s*(.*)$') {
            $foundWatch = $true
            if ($Matches[1].Trim().ToLowerInvariant() -ne 'true') {
                $lines[$i] = 'enable_luau_watch = true'
                $changed = $true
            }
        }
        if ($inLuau -and $t -match '^max_source_bytes\s*=\s*(\d+)') {
            $foundMaxBytes = $true
            if ([int]$Matches[1] -lt 262144) {
                $lines[$i] = 'max_source_bytes = 262144'
                $changed = $true
            }
        }
        if ($inLuau -and $t -match '^max_scripts\s*=\s*(\d+)') {
            $foundMaxScripts = $true
            if ([int]$Matches[1] -lt 128) {
                $lines[$i] = 'max_scripts = 128'
                $changed = $true
            }
        }
    }

    if (-not $foundWatch) {
        $lines.Insert(0, 'enable_luau_watch = true')
        if ($luauInsertAt -ge 0) { $luauInsertAt++ }
        $changed = $true
    }
    if (-not $hasLuauSection) {
        $lines.Add('')
        $lines.Add('[luau]')
        $lines.Add('max_scripts = 128')
        $lines.Add('max_source_bytes = 262144')
        $changed = $true
    } else {
        if ($luauInsertAt -lt 0) { $luauInsertAt = $lines.Count }
        if (-not $foundMaxBytes) {
            $lines.Insert($luauInsertAt, 'max_source_bytes = 262144')
            $changed = $true
        }
        if (-not $foundMaxScripts) {
            $lines.Insert($luauInsertAt, 'max_scripts = 128')
            $changed = $true
        }
    }

    if ($changed) {
        $out = ($lines -join "`r`n").TrimEnd() + "`r`n"
        [System.IO.File]::WriteAllText($ini, $out, $utf8NoBom)
        return 'updated'
    }
    return 'ok'
}

function Pick-Folder {
    Add-Type -AssemblyName System.Windows.Forms | Out-Null
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = Msg 'Selecione a pasta do seu port do GTA VI (onde fica clancy-game.exe, vodka.exe, sherex-launcher.exe ou vise_core.dll)' 'Select your GTA VI port folder (containing clancy-game.exe, vodka.exe, sherex-launcher.exe, or vise_core.dll)'
    $dlg.ShowNewFolderButton = $false
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        return $dlg.SelectedPath
    }
    return ''
}

if (-not $Action) {
    Write-Host ''
    Write-Host '  ============================================================' -ForegroundColor DarkYellow
    Write-Host '    SHEREX SMOKING OVERHAUL - Universal Installer (GTA VI)' -ForegroundColor Yellow
    Write-Host '    Cigarette, Cigar & Joint | 11 Languages | All VISE Ports' -ForegroundColor Gray
    Write-Host '  ============================================================' -ForegroundColor DarkYellow
    Write-Host ''
    Write-Host (Msg '  [1] Instalar / Atualizar mod' '  [1] Install / Update mod') -ForegroundColor Green
    Write-Host (Msg '  [2] Desinstalar mod'          '  [2] Uninstall mod') -ForegroundColor Red
    Write-Host (Msg '  [3] Sair'                     '  [3] Exit') -ForegroundColor Gray
    Write-Host ''
    $choice = Read-Host (Msg '  Escolha (1/2/3)' '  Choose (1/2/3)')
    if ($choice -eq '1') { $Action = 'install' }
    elseif ($choice -eq '2') { $Action = 'uninstall' }
    else { exit 0 }
}

if (-not $TargetDir) {
    # Auto-detect if extracted directly inside a port folder
    $parentInfo = Test-PortFolder (Split-Path -Parent $root)
    if ($null -ne $parentInfo) {
        $TargetDir = Split-Path -Parent $root
        Write-Host (Msg ("  Pasta detectada automaticamente: " + $TargetDir) ("  Auto-detected port folder: " + $TargetDir)) -ForegroundColor Cyan
    } else {
        Write-Host (Msg '  Abrindo seletor de pasta...' '  Opening folder picker...') -ForegroundColor Cyan
        $TargetDir = Pick-Folder
    }
}

if (-not $TargetDir -or -not (Test-Path $TargetDir)) {
    Write-Host (Msg '  Nenhuma pasta selecionada. Cancelado.' '  No folder selected. Cancelled.') -ForegroundColor Yellow
    exit 1
}

$info = Test-PortFolder $TargetDir
if ($null -eq $info) {
    Write-Host (Msg '  AVISO: Nao reconheci um port padrao nessa pasta; vou instalar no padrao VISE (scripts\).' '  WARNING: Standard port executable not found here; installing using standard VISE layout (scripts\).') -ForegroundColor Yellow
    $info = @{ Kind = 'vise'; Label = 'VISE (custom)'; HasSherex = $false; HasVise = $false }
} else {
    Write-Host (Msg ("  Port detectado: " + $info.Label) ("  Detected port: " + $info.Label)) -ForegroundColor Cyan
}

# Build list of VISE roots to update
$viseRoots = [System.Collections.Generic.List[string]]::new()
if ($info.Kind -eq 'native') {
    $modVise = Join-Path $TargetDir 'mods\vise'
    $viseRoots.Add($modVise)
    if ($info.HasSherex -or (Test-Path (Join-Path $TargetDir 'scripts')) -or (Test-Path (Join-Path $TargetDir 'vise.ini'))) {
        $viseRoots.Add($TargetDir)
    }
} else {
    $viseRoots.Add($TargetDir)
    if (Test-Path (Join-Path $TargetDir 'mods\vise')) {
        $viseRoots.Add((Join-Path $TargetDir 'mods\vise'))
    }
}

if ($Action -eq 'uninstall') {
    $removed = 0
    foreach ($vr in $viseRoots) {
        $sd = Get-ScriptsDirFromIni $vr
        foreach ($cand in @((Join-Path $sd 'cigarro.luau'), (Join-Path $vr 'scripts\cigarro.luau'))) {
            if (Test-Path $cand) {
                Remove-Item -LiteralPath $cand -Force
                Write-Host ("  - " + $cand) -ForegroundColor Yellow
                $removed++
            }
        }
    }
    if ($removed -gt 0) {
        Write-Host (Msg '  Desinstalado com sucesso!' '  Uninstalled successfully!') -ForegroundColor Green
    } else {
        Write-Host (Msg '  O mod nao estava instalado nessa pasta.' '  Mod was not installed in this folder.') -ForegroundColor Yellow
    }
    exit 0
}

# Install / Update
foreach ($vr in $viseRoots) {
    if (-not (Test-Path $vr)) { New-Item -ItemType Directory -Force -Path $vr | Out-Null }
    $sd = Get-ScriptsDirFromIni $vr
    if (-not (Test-Path $sd)) { New-Item -ItemType Directory -Force -Path $sd | Out-Null }
    $dst = Join-Path $sd 'cigarro.luau'
    Copy-Item -LiteralPath $srcScript -Destination $dst -Force
    Write-Host ("  + " + $dst) -ForegroundColor Green

    $iniStatus = Ensure-ViseIni $vr
    if ($iniStatus -ne 'ok') {
        Write-Host (Msg ("  * vise.ini " + $iniStatus + " em " + $vr + " (enable_luau_watch=true, max_source_bytes=262144)") ("  * vise.ini " + $iniStatus + " in " + $vr + " (enable_luau_watch=true, max_source_bytes=262144)")) -ForegroundColor Cyan
    }
}

if (-not $info.HasVise) {
    Write-Host ''
    Write-Host (Msg '  ATENCAO: vise_core.dll nao foi encontrado nessa pasta.' '  NOTE: vise_core.dll was not found in this folder.') -ForegroundColor Yellow
    Write-Host (Msg '  Este mod precisa do VISE 1.2.5+ (vise_core.dll + vise-luau.asi + vise-menu.asi).' '  This mod requires VISE 1.2.5+ (vise_core.dll + vise-luau.asi + vise-menu.asi).') -ForegroundColor Yellow
    Write-Host '  https://github.com/letilav0/VISE/releases' -ForegroundColor White
}

Write-Host ''
Write-Host (Msg '  Instalacao concluida! Pode abrir o jogo normalmente.' '  Installation complete! Launch the game normally.') -ForegroundColor Green
Write-Host (Msg '  Controles: 2xJ (boca/mao) | Segurar J (tragar) | Segurar K (soltar) | F5 (menu)' '  Controls: 2xJ (mouth/hand) | Hold J (puff) | Hold K (drop) | F5 (menu)') -ForegroundColor Gray
exit 0
