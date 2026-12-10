<#
  Full Dive Tech v2 - gerenciador de versoes do projeto Full Dive
  - Verifica um canal de atualizacao (manifest.json via HTTPS ou arquivo local)
  - Baixa o pacote do jogo, confere SHA-256, instala em pasta versionada
  - Mantem versoes anteriores para rollback
  - Executa a versao atual e mostra documentacao/changelog

  Seguranca: o manifest remoto NAO executa comandos. Ele so pode apontar
  para um .zip HTTPS cujo SHA-256 precisa bater. O executavel lancado e
  sempre um .exe de dentro da pasta da versao instalada.
#>
param(
    [switch]$Check,
    [switch]$Launch,
    [string]$InstallZip,
    [string]$Version,
    [string]$Manifest
)

$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

$script:AppRoot   = Split-Path -Parent $PSScriptRoot
$script:DataRoot  = Join-Path $env:LOCALAPPDATA 'FullDiveTechV2'
$script:VersionsDir = Join-Path $script:DataRoot 'versions'
$script:CacheDir    = Join-Path $script:DataRoot 'cache'
$script:StatePath   = Join-Path $script:DataRoot 'state.json'
$script:UserConfigPath = Join-Path $script:DataRoot 'config.json'
$script:DefaultConfigPath = Join-Path $script:AppRoot 'config.json'
$script:LatestManifest = $null
$script:LogBox = $null
$script:StatusLabel = $null
$script:ProgressBar = $null
$script:ProgressLabel = $null
$script:GuiMode = $false
$script:LogDir = Join-Path $script:DataRoot 'logs'
$script:LogPath = Join-Path $script:LogDir 'fulldivetech-v2.log'

foreach ($d in @($script:DataRoot, $script:VersionsDir, $script:CacheDir, $script:LogDir)) {
    try { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } } catch {}
}

function Write-LogFile([string]$Line) {
    try {
        if ((Test-Path $script:LogPath) -and (Get-Item $script:LogPath).Length -gt 1MB) {
            Move-Item $script:LogPath ($script:LogPath + '.old') -Force
        }
        Add-Content -Path $script:LogPath -Value $Line -Encoding UTF8
    } catch {}
}

# Instancia antiga travada (processo sem janela) e encerrada; se ja houver
# uma janela aberta, esta copia avisa e sai em vez de empilhar processos.
function Resolve-OtherInstances {
    try {
        $others = @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
            Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -match 'FullDiveTechV2\.ps1' })
        foreach ($o in $others) {
            $proc = Get-Process -Id $o.ProcessId -ErrorAction SilentlyContinue
            if (-not $proc) { continue }
            if ($proc.MainWindowTitle) {
                try { Add-Type -AssemblyName System.Windows.Forms; [Windows.Forms.MessageBox]::Show('O Full Dive Tech v2 ja esta aberto.', 'Full Dive Tech v2', 'OK', 'Information') | Out-Null } catch {}
                exit 0
            }
            Write-LogFile "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] Encerrando instancia travada sem janela (PID $($o.ProcessId))."
            Stop-Process -Id $o.ProcessId -Force -ErrorAction SilentlyContinue
        }
    } catch { Write-LogFile "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] Aviso ao checar instancias: $($_.Exception.Message)" }
}

function Write-Log([string]$Message) {
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Write-LogFile ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message)
    if (-not $script:GuiMode) { Write-Host $line }
    if ($script:LogBox) {
        $script:LogBox.AppendText($line + "`r`n")
        $script:LogBox.SelectionStart = $script:LogBox.Text.Length
        $script:LogBox.ScrollToCaret()
    }
    if ($script:StatusLabel) { $script:StatusLabel.Text = $Message }
}

function Set-Progress([int]$Percent) {
    if ($script:ProgressBar) {
        $script:ProgressBar.Value = [Math]::Max(0, [Math]::Min(100, $Percent))
        $script:ProgressBar.Visible = $true
    }
    if ($script:ProgressLabel) {
        $script:ProgressLabel.Text = "$Percent%"
        $script:ProgressLabel.Visible = $true
    }
    if ($script:StatusLabel) { $script:StatusLabel.Text = "Baixando atualização..." }
}

function Read-JsonFile([string]$Path, $Default) {
    if (Test-Path $Path) {
        try {
            $raw = Get-Content -Raw -Encoding UTF8 $Path
            if ([string]::IsNullOrWhiteSpace($raw)) { throw 'arquivo vazio' }
            return ($raw | ConvertFrom-Json)
        } catch {
            # Arquivo corrompido nao pode impedir a abertura: guarda copia e usa o padrao.
            try {
                $backup = $Path + '.corrompido-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
                Move-Item $Path $backup -Force
                Write-Log "Arquivo ilegivel ($([IO.Path]::GetFileName($Path))) movido para backup; usando padrao."
            } catch {}
        }
    }
    return $Default
}

function Save-JsonFile([string]$Path, $Object) {
    $tmp = $Path + '.tmp'
    $Object | ConvertTo-Json -Depth 8 | Set-Content -Encoding UTF8 $tmp
    Move-Item $tmp $Path -Force
}

function Get-Config {
    $cfg = Read-JsonFile $script:DefaultConfigPath ([pscustomobject]@{})
    $user = Read-JsonFile $script:UserConfigPath $null
    if ($user) { $cfg = $user }
    if (-not $cfg.PSObject.Properties['channelUrl']) { $cfg | Add-Member channelUrl '' }
    if (-not $cfg.PSObject.Properties['autoUpdate']) { $cfg | Add-Member autoUpdate $true }
    if (-not $cfg.PSObject.Properties['channelName']) { $cfg | Add-Member channelName 'stable' }
    if ($cfg.channelUrl -isnot [string]) { $cfg.channelUrl = '' }
    $cfg.autoUpdate = [bool]$cfg.autoUpdate
    return $cfg
}

function Save-Config($Config) { Save-JsonFile $script:UserConfigPath $Config }

function Get-State {
    $state = Read-JsonFile $script:StatePath $null
    if (-not $state) {
        $state = [pscustomobject]@{ currentVersion = $null; history = @(); lastCheck = $null }
    }
    if (-not $state.PSObject.Properties['history']) { $state | Add-Member history @() }
    if (-not $state.PSObject.Properties['currentVersion']) { $state | Add-Member currentVersion $null }
    if (-not $state.PSObject.Properties['lastCheck']) { $state | Add-Member lastCheck $null }
    $state.history = @($state.history | Where-Object { $_ -is [string] -and $_ })
    return $state
}

function Save-State($State) { Save-JsonFile $script:StatePath $State }

function Compare-Version([string]$A, [string]$B) {
    if (-not $A) { return -1 }
    if (-not $B) { return 1 }
    $pa = @($A -replace '^v','' -split '[.\-]' | ForEach-Object { if ($_ -match '^\d+$') { [int]$_ } else { 0 } })
    $pb = @($B -replace '^v','' -split '[.\-]' | ForEach-Object { if ($_ -match '^\d+$') { [int]$_ } else { 0 } })
    $n = [Math]::Max($pa.Count, $pb.Count)
    for ($i = 0; $i -lt $n; $i++) {
        $x = if ($i -lt $pa.Count) { $pa[$i] } else { 0 }
        $y = if ($i -lt $pb.Count) { $pb[$i] } else { 0 }
        if ($x -lt $y) { return -1 }
        if ($x -gt $y) { return 1 }
    }
    return 0
}

function Get-Manifest([string]$Source) {
    if (-not $Source) { throw 'Nenhum canal configurado. Cole a URL do manifest.json em Configurações.' }
    if ($Source -match '^https://') {
        Write-Log "Consultando canal: $Source"
        return Invoke-RestMethod -Uri $Source -UseBasicParsing -TimeoutSec 10
    }
    if ($Source -match '^http://') { throw 'Canal precisa ser HTTPS.' }
    if (Test-Path $Source) {
        return (Get-Content -Raw -Encoding UTF8 $Source | ConvertFrom-Json)
    }
    throw "Canal nao encontrado: $Source"
}

function Get-Sha256([string]$Path) {
    return (Get-FileHash -Algorithm SHA256 -Path $Path).Hash.ToLowerInvariant()
}

function Expand-ZipSafe([string]$ZipPath, [string]$Destination) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    if (-not (Test-Path $Destination)) { New-Item -ItemType Directory -Path $Destination -Force | Out-Null }
    $destFull = [IO.Path]::GetFullPath($Destination)
    $archive = [IO.Compression.ZipFile]::OpenRead($ZipPath)
    try {
        foreach ($entry in $archive.Entries) {
            $target = [IO.Path]::GetFullPath((Join-Path $destFull $entry.FullName))
            if (-not $target.StartsWith($destFull, [StringComparison]::OrdinalIgnoreCase)) {
                throw "Entrada insegura no zip: $($entry.FullName)"
            }
            if ($entry.FullName.EndsWith('/') -or $entry.FullName.EndsWith('\')) {
                New-Item -ItemType Directory -Path $target -Force | Out-Null
                continue
            }
            $parent = Split-Path -Parent $target
            if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
        }
    } finally { $archive.Dispose() }
}

function Find-GameExe([string]$VersionDir, [string]$Preferred) {
    if ($Preferred) {
        $candidate = Join-Path $VersionDir $Preferred
        if (Test-Path $candidate) { return $candidate }
    }
    foreach ($knownName in @('OpenMMORPG.exe')) {
        $known = Join-Path $VersionDir $knownName
        if (Test-Path $known) { return $known }
    }
    $exe = Get-ChildItem -Path $VersionDir -Filter '*.exe' -Recurse -File |
        Where-Object { $_.Name -notmatch 'FullDiveTech|unins|setup|UnityCrashHandler' } |
        Select-Object -First 1
    if ($exe) { return $exe.FullName }
    return $null
}

function Install-Package([string]$ZipPath, [string]$Version, [string]$ExpectedSha256, [string]$PreferredExe) {
    if (-not (Test-Path $ZipPath)) { throw "Pacote nao encontrado: $ZipPath" }
    if ($ExpectedSha256) {
        $actual = Get-Sha256 $ZipPath
        if ($actual -ne $ExpectedSha256.ToLowerInvariant()) {
            throw "SHA-256 nao bate. Esperado $ExpectedSha256, recebido $actual. Instalacao cancelada."
        }
        Write-Log 'SHA-256 conferido.'
    }
    $safeVersion = ($Version -replace '[^A-Za-z0-9.\-]', '_')
    $versionDir = Join-Path $script:VersionsDir $safeVersion
    $staging = Join-Path $script:CacheDir ("staging-" + $safeVersion)
    if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
    Write-Log "Instalando versao $Version..."
    Expand-ZipSafe $ZipPath $staging
    $exe = Find-GameExe $staging $PreferredExe
    if (-not $exe) { throw 'Nenhum executavel do jogo encontrado dentro do pacote.' }
    if (Test-Path $versionDir) { Remove-Item $versionDir -Recurse -Force }
    Move-Item $staging $versionDir
    $state = Get-State
    if ($state.currentVersion -and $state.currentVersion -ne $Version) {
        $state.history = @($state.currentVersion) + @($state.history | Where-Object { $_ -ne $state.currentVersion })
    }
    $state.currentVersion = $Version
    Save-State $state
    Write-Log "Versao $Version instalada e definida como atual."
    return $versionDir
}

function Download-Package($Latest) {
    $url = [string]$Latest.downloadUrl
    if ($url -notmatch '^https://') { throw 'downloadUrl do manifest precisa ser HTTPS.' }
    if (-not $Latest.sha256) { throw 'Manifest sem sha256. Por seguranca, nao vou baixar.' }
    $fileName = 'FullDive-' + ($Latest.version -replace '[^A-Za-z0-9.\-]', '_') + '.zip'
    $dest = Join-Path $script:CacheDir $fileName
    if ((Test-Path $dest) -and $Latest.sha256 -and ((Get-Sha256 $dest) -eq ([string]$Latest.sha256).ToLowerInvariant())) {
        Write-Log 'Pacote ja estava baixado e conferido; reaproveitando.'
        return $dest
    }
    Write-Log "Baixando $($Latest.label) ($([Math]::Round($Latest.sizeBytes/1MB,1)) MB)..."
    if ($Latest.parts) {
        $out = [IO.File]::Create($dest)
        try {
            $idx = 0
            foreach ($part in @($Latest.parts)) {
                $idx++
                $partUrl = [string]$part.url
                if ($partUrl -notmatch '^https://') { throw 'URL de parte do manifest precisa ser HTTPS.' }
                $partFile = "$dest.part$idx"
                Write-Log "Baixando parte $idx de $(@($Latest.parts).Count)..."
                $oldProgress = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
                try { Invoke-WebRequest -Uri $partUrl -OutFile $partFile -UseBasicParsing -TimeoutSec 600 } finally { $ProgressPreference = $oldProgress }
                if ($part.sha256 -and ((Get-Sha256 $partFile) -ne ([string]$part.sha256).ToLowerInvariant())) { throw "SHA-256 da parte $idx nao bate." }
                $in = [IO.File]::OpenRead($partFile)
                try { $in.CopyTo($out) } finally { $in.Close() }
                Remove-Item $partFile -Force -ErrorAction SilentlyContinue
                Set-Progress ([Math]::Round(100 * $idx / @($Latest.parts).Count))
            }
        } finally { $out.Close() }
        return $dest
    }
    try {
        # Remove job BITS antigo do mesmo destino, que seguraria o arquivo.
        Get-BitsTransfer -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -eq 'Full Dive Tech v2' } |
            ForEach-Object { Remove-BitsTransfer -BitsJob $_ -ErrorAction SilentlyContinue }
        $job = Start-BitsTransfer -Source $url -Destination $dest -Asynchronous -DisplayName 'Full Dive Tech v2'
        $lastBytes = -1; $lastProgress = Get-Date
        while ($job.JobState -in @('Transferring','Connecting','Queued','TransientError')) {
            if ($job.BytesTransferred -ne $lastBytes) { $lastBytes = $job.BytesTransferred; $lastProgress = Get-Date }
            if (((Get-Date) - $lastProgress).TotalSeconds -gt 60) {
                Remove-BitsTransfer -BitsJob $job -ErrorAction SilentlyContinue
                throw 'download sem progresso por 60 segundos'
            }
            if ($job.BytesTotal -gt 0) {
                $pct = [Math]::Round(100 * $job.BytesTransferred / $job.BytesTotal)
                Set-Progress $pct
            }
            Start-Sleep -Milliseconds 700
            try { [System.Windows.Forms.Application]::DoEvents() } catch {}
            $job = Get-BitsTransfer -JobId $job.JobId
        }
        if ($job.JobState -ne 'Transferred') { throw "BITS terminou em estado $($job.JobState)" }
        Complete-BitsTransfer -BitsJob $job
    } catch {
        Write-Log "BITS falhou ($($_.Exception.Message)). Tentando download direto..."
        Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 300
    }
    return $dest
}

function Update-FromChannel([bool]$Force) {
    $cfg = Get-Config
    $source = if ($Manifest) { $Manifest } else { [string]$cfg.channelUrl }
    $manifestData = Get-Manifest $source
    $script:LatestManifest = $manifestData
    $latest = $manifestData.latest
    $state = Get-State
    $state.lastCheck = (Get-Date).ToString('o')
    Save-State $state
    Write-Log "Canal: $($manifestData.channel) | ultima versao: $($latest.version) ($($latest.label)) | instalada: $($state.currentVersion)"
    $cmp = Compare-Version ([string]$latest.version) ([string]$state.currentVersion)
    if ($cmp -le 0 -and -not $Force) {
        Write-Log 'Voce ja esta na versao mais nova.'
        return $false
    }
    $zip = Download-Package $latest
    Install-Package $zip ([string]$latest.version) ([string]$latest.sha256) ([string]$latest.exe) | Out-Null
    return $true
}

function Start-CurrentGame {
    $state = Get-State
    if (-not $state.currentVersion) { throw 'Nenhuma versao instalada ainda. Atualize ou importe um zip.' }
    $safeVersion = ($state.currentVersion -replace '[^A-Za-z0-9.\-]', '_')
    $versionDir = Join-Path $script:VersionsDir $safeVersion
    $exe = Find-GameExe $versionDir $null
    if (-not $exe) { throw "Executavel nao encontrado em $versionDir" }
    Write-Log "Abrindo $($state.currentVersion): $exe"
    Start-Process -FilePath $exe -WorkingDirectory (Split-Path -Parent $exe)
}

function Set-CurrentVersion([string]$Version) {
    $safeVersion = ($Version -replace '[^A-Za-z0-9.\-]', '_')
    $versionDir = Join-Path $script:VersionsDir $safeVersion
    if (-not (Test-Path $versionDir)) { throw "Versao $Version nao esta instalada." }
    $state = Get-State
    if ($state.currentVersion -and $state.currentVersion -ne $Version) {
        $state.history = @($state.currentVersion) + @($state.history | Where-Object { $_ -ne $state.currentVersion })
    }
    $state.currentVersion = $Version
    Save-State $state
    Write-Log "Versao atual agora e $Version."
}

# ---------- CLI ----------
Resolve-OtherInstances
if ($Check -or $Launch -or $InstallZip) {
    try {
        if ($InstallZip) {
            if (-not $Version) { throw 'Use -Version junto com -InstallZip.' }
            Install-Package $InstallZip $Version $null $null | Out-Null
        }
        if ($Check) { Update-FromChannel $false | Out-Null }
        if ($Launch) { Start-CurrentGame }
        exit 0
    } catch {
        Write-Log "ERRO: $($_.Exception.Message)"
        Write-Host "ERRO: $($_.Exception.Message)"
        exit 1
    }
}

# ---------- GUI ----------
$script:GuiMode = $true
try {
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$bg = [Drawing.Color]::FromArgb(13, 13, 18)
$panel = [Drawing.Color]::FromArgb(26, 26, 34)
$accent = [Drawing.Color]::FromArgb(255, 77, 94)
$colorText = [Drawing.Color]::FromArgb(240, 242, 248)
$muted = [Drawing.Color]::FromArgb(165, 165, 180)

$form = New-Object Windows.Forms.Form
$form.Text = 'Full Dive Tech v2'
$form.Size = New-Object Drawing.Size(1020, 680)
$form.StartPosition = 'CenterScreen'
$form.BackColor = $bg
$form.ForeColor = $colorText
$form.Font = New-Object Drawing.Font('Segoe UI', 10)

$title = New-Object Windows.Forms.Label
$title.Text = 'FULL DIVE TECH'
$title.Font = New-Object Drawing.Font('Segoe UI', 22, [Drawing.FontStyle]::Bold)
$title.ForeColor = $accent
$title.Location = New-Object Drawing.Point(24, 16)
$title.AutoSize = $true
$form.Controls.Add($title)

$subtitle = New-Object Windows.Forms.Label
$subtitle.Text = 'Central de versões, atualizações e documentação do projeto Full Dive'
$subtitle.ForeColor = $muted
$subtitle.Location = New-Object Drawing.Point(26, 56)
$subtitle.AutoSize = $true
$form.Controls.Add($subtitle)

$script:VersionLabel = New-Object Windows.Forms.Label
$script:VersionLabel.Location = New-Object Drawing.Point(26, 86)
$script:VersionLabel.AutoSize = $true
$form.Controls.Add($script:VersionLabel)

$script:StatusLabel = New-Object Windows.Forms.Label
$script:StatusLabel.Location = New-Object Drawing.Point(26, 112)
$script:StatusLabel.Size = New-Object Drawing.Size(950, 24)
$script:StatusLabel.ForeColor = $muted
$form.Controls.Add($script:StatusLabel)

$script:ProgressBar = New-Object Windows.Forms.ProgressBar
$script:ProgressBar.Location = New-Object Drawing.Point(26, 138)
$script:ProgressBar.Size = New-Object Drawing.Size(880, 10)
$script:ProgressBar.Minimum = 0
$script:ProgressBar.Maximum = 100
$script:ProgressBar.Value = 0
$script:ProgressBar.Style = 'Continuous'
$script:ProgressBar.ForeColor = $accent
$script:ProgressBar.BackColor = $panel
$script:ProgressBar.Visible = $false
$form.Controls.Add($script:ProgressBar)

$script:ProgressLabel = New-Object Windows.Forms.Label
$script:ProgressLabel.Location = New-Object Drawing.Point(916, 130)
$script:ProgressLabel.Size = New-Object Drawing.Size(60, 24)
$script:ProgressLabel.ForeColor = $accent
$script:ProgressLabel.Font = New-Object Drawing.Font('Segoe UI', 11, [Drawing.FontStyle]::Bold)
$script:ProgressLabel.Visible = $false
$form.Controls.Add($script:ProgressLabel)

function New-Button([string]$Text, [int]$X, [int]$Y, [int]$W) {
    $b = New-Object Windows.Forms.Button
    $b.Text = $Text
    $b.Location = New-Object Drawing.Point($X, $Y)
    $b.Size = New-Object Drawing.Size($W, 42)
    $b.BackColor = $panel
    $b.ForeColor = $colorText
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderColor = $accent
    return $b
}

$btnPlay = New-Button 'JOGAR' 26 160 170
$btnPlay.BackColor = $accent
$btnPlay.ForeColor = [Drawing.Color]::Black
$btnPlay.Font = New-Object Drawing.Font('Segoe UI', 12, [Drawing.FontStyle]::Bold)
$form.Controls.Add($btnPlay)

$btnUpdate = New-Button 'Verificar atualização' 210 160 210
$form.Controls.Add($btnUpdate)

$btnImport = New-Button 'Importar zip local' 434 160 190
$form.Controls.Add($btnImport)

$btnFolder = New-Button 'Abrir pasta' 638 160 150
$form.Controls.Add($btnFolder)

$tabs = New-Object Windows.Forms.TabControl
$tabs.Location = New-Object Drawing.Point(26, 220)
$tabs.Size = New-Object Drawing.Size(950, 402)
$form.Controls.Add($tabs)

function New-Tab([string]$Text) {
    $page = New-Object Windows.Forms.TabPage
    $page.Text = $Text
    $page.BackColor = $panel
    $page.ForeColor = $colorText
    $tabs.TabPages.Add($page)
    return $page
}

# Aba novidades
$pageNews = New-Tab 'Novidades'
$newsBox = New-Object Windows.Forms.TextBox
$newsBox.Multiline = $true
$newsBox.ReadOnly = $true
$newsBox.ScrollBars = 'Vertical'
$newsBox.Dock = 'Fill'
$newsBox.BackColor = $panel
$newsBox.ForeColor = $colorText
$newsBox.Font = New-Object Drawing.Font('Consolas', 10)
$pageNews.Controls.Add($newsBox)

# Aba versoes
$pageVersions = New-Tab 'Versões instaladas'
$versionList = New-Object Windows.Forms.ListBox
$versionList.Location = New-Object Drawing.Point(12, 12)
$versionList.Size = New-Object Drawing.Size(560, 330)
$versionList.BackColor = $bg
$versionList.ForeColor = $colorText
$pageVersions.Controls.Add($versionList)
$btnUseVersion = New-Button 'Usar versão selecionada' 590 12 250
$pageVersions.Controls.Add($btnUseVersion)
$btnRollback = New-Button 'Voltar para anterior' 590 66 250
$pageVersions.Controls.Add($btnRollback)

# Aba documentacao
$pageDocs = New-Tab 'Documentação'
$docList = New-Object Windows.Forms.ListBox
$docList.Location = New-Object Drawing.Point(12, 12)
$docList.Size = New-Object Drawing.Size(240, 330)
$docList.BackColor = $bg
$docList.ForeColor = $colorText
$pageDocs.Controls.Add($docList)
$docBox = New-Object Windows.Forms.TextBox
$docBox.Multiline = $true
$docBox.ReadOnly = $true
$docBox.ScrollBars = 'Vertical'
$docBox.Location = New-Object Drawing.Point(266, 12)
$docBox.Size = New-Object Drawing.Size(660, 360)
$docBox.BackColor = $panel
$docBox.ForeColor = $colorText
$docBox.Font = New-Object Drawing.Font('Consolas', 9.5)
$pageDocs.Controls.Add($docBox)

# Aba configuracoes
$pageConfig = New-Tab 'Configurações'
$cfgLabel = New-Object Windows.Forms.Label
$cfgLabel.Text = 'URL do canal de atualização (manifest.json HTTPS):'
$cfgLabel.Location = New-Object Drawing.Point(12, 16)
$cfgLabel.AutoSize = $true
$pageConfig.Controls.Add($cfgLabel)
$channelBox = New-Object Windows.Forms.TextBox
$channelBox.Location = New-Object Drawing.Point(12, 44)
$channelBox.Size = New-Object Drawing.Size(900, 28)
$pageConfig.Controls.Add($channelBox)
$autoCheck = New-Object Windows.Forms.CheckBox
$autoCheck.Text = 'Baixar e instalar atualizações automaticamente ao abrir'
$autoCheck.Location = New-Object Drawing.Point(12, 88)
$autoCheck.AutoSize = $true
$pageConfig.Controls.Add($autoCheck)
$btnSaveConfig = New-Button 'Salvar configurações' 12 124 240
$pageConfig.Controls.Add($btnSaveConfig)
$cfgHint = New-Object Windows.Forms.Label
$cfgHint.Text = 'O canal e publicado pelo Muse: manifest.json + pacote .zip com SHA-256. Sem canal, use "Importar zip local".'
$cfgHint.Location = New-Object Drawing.Point(12, 182)
$cfgHint.Size = New-Object Drawing.Size(900, 44)
$cfgHint.ForeColor = $muted
$pageConfig.Controls.Add($cfgHint)

# Aba registro
$pageLog = New-Tab 'Registro'
$script:LogBox = New-Object Windows.Forms.TextBox
$script:LogBox.Multiline = $true
$script:LogBox.ReadOnly = $true
$script:LogBox.ScrollBars = 'Vertical'
$script:LogBox.Dock = 'Fill'
$script:LogBox.BackColor = $bg
$script:LogBox.ForeColor = $colorText
$script:LogBox.Font = New-Object Drawing.Font('Consolas', 9.5)
$pageLog.Controls.Add($script:LogBox)

function Refresh-Ui {
  try {
    $state = Get-State
    $cfg = Get-Config
    $current = if ($state.currentVersion) { $state.currentVersion } else { 'nenhuma' }
    $script:VersionLabel.Text = "Versão instalada: $current    Canal: $($cfg.channelName)"
    $channelBox.Text = [string]$cfg.channelUrl
    $autoCheck.Checked = [bool]$cfg.autoUpdate
    $versionList.Items.Clear()
    if (Test-Path $script:VersionsDir) {
        Get-ChildItem $script:VersionsDir -Directory | Sort-Object Name -Descending | ForEach-Object {
            $mark = if ($_.Name -eq ($state.currentVersion -replace '[^A-Za-z0-9.\-]', '_')) { '  <- atual' } else { '' }
            $versionList.Items.Add($_.Name + $mark) | Out-Null
        }
    }
    $docList.Items.Clear()
    $docsDir = Join-Path $script:AppRoot 'docs'
    if (Test-Path $docsDir) {
        Get-ChildItem $docsDir -Filter '*.md' | Sort-Object Name | ForEach-Object { $docList.Items.Add($_.Name) | Out-Null }
    }
    $changelog = Join-Path $docsDir 'CHANGELOG.md'
    if (Test-Path $changelog) { $newsBox.Text = Get-Content -Raw -Encoding UTF8 $changelog }
    if ($script:LatestManifest -and $script:LatestManifest.latest.notes) {
        $newsBox.Text = "Ultima versao do canal: $($script:LatestManifest.latest.version) - $($script:LatestManifest.latest.label)`r`n`r`n$($script:LatestManifest.latest.notes)`r`n`r`n---`r`n`r`n" + $newsBox.Text
    }
  } catch { Write-Log "Aviso ao atualizar a tela: $($_.Exception.Message)" }
}

function Invoke-Safe([scriptblock]$Action) {
    try { & $Action } catch {
        Write-Log "ERRO: $($_.Exception.Message)"
        [Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Full Dive Tech v2', 'OK', 'Error') | Out-Null
    }
    Refresh-Ui
}

$btnPlay.Add_Click({ Invoke-Safe { Start-CurrentGame } })
$btnUpdate.Add_Click({ Invoke-Safe { Update-FromChannel $false | Out-Null } })
$btnFolder.Add_Click({ Start-Process explorer.exe $script:DataRoot })
$btnImport.Add_Click({
    Invoke-Safe {
        $dialog = New-Object Windows.Forms.OpenFileDialog
        $dialog.Filter = 'Pacote do jogo (*.zip)|*.zip'
        $dialog.Title = 'Escolha o zip da versao'
        if ($dialog.ShowDialog() -eq 'OK') {
            Add-Type -AssemblyName Microsoft.VisualBasic
            $version = [Microsoft.VisualBasic.Interaction]::InputBox('Qual e a versao deste pacote? Ex.: 0.7.0', 'Full Dive Tech v2', '0.7.0')
            if ($version) { Install-Package $dialog.FileName $version $null $null | Out-Null }
        }
    }
})
$btnUseVersion.Add_Click({
    Invoke-Safe {
        if ($versionList.SelectedItem) {
            $selected = ([string]$versionList.SelectedItem) -replace '\s+<- atual$', ''
            Set-CurrentVersion $selected
        }
    }
})
$btnRollback.Add_Click({
    Invoke-Safe {
        $state = Get-State
        $previous = @($state.history | Where-Object { $_ }) | Select-Object -First 1
        if (-not $previous) { throw 'Nao ha versao anterior registrada.' }
        Set-CurrentVersion $previous
    }
})
$btnSaveConfig.Add_Click({
    Invoke-Safe {
        $cfg = Get-Config
        $cfg.channelUrl = $channelBox.Text.Trim()
        $cfg.autoUpdate = $autoCheck.Checked
        Save-Config $cfg
        Write-Log 'Configurações salvas.'
    }
})
$docList.Add_SelectedIndexChanged({
    if ($docList.SelectedItem) {
        $path = Join-Path (Join-Path $script:AppRoot 'docs') ([string]$docList.SelectedItem)
        if (Test-Path $path) { $docBox.Text = Get-Content -Raw -Encoding UTF8 $path }
    }
})

Refresh-Ui
Write-Log 'Full Dive Tech v2 aberto.'
# Janela aparece primeiro; rede/atualizacao so depois, via timer, com timeout.
$script:StartupTimer = New-Object Windows.Forms.Timer
$script:StartupTimer.Interval = 600
$script:StartupTimer.Add_Tick({
    $script:StartupTimer.Stop()
    try {
        $cfg = Get-Config
        if ($cfg.channelUrl) {
            if ($cfg.autoUpdate) {
                try { Update-FromChannel $false | Out-Null }
                catch { Write-Log "Nao consegui verificar atualizacao agora: $($_.Exception.Message) Voce pode jogar a versao instalada ou tentar de novo no botao." }
            } else {
                try {
                    $manifestData = Get-Manifest ([string]$cfg.channelUrl)
                    $script:LatestManifest = $manifestData
                    Write-Log "Ultima versao no canal: $($manifestData.latest.version)"
                } catch { Write-Log "Nao consegui consultar o canal agora: $($_.Exception.Message)" }
            }
        } else {
            Write-Log 'Canal de atualizacao ainda nao configurado. Importe um zip local ou configure em Configurações.'
        }
    } catch { Write-Log "Aviso na abertura: $($_.Exception.Message)" }
    Refresh-Ui
})
$form.Add_Shown({
    $form.Activate()
    $form.BringToFront()
    $script:StartupTimer.Start()
})

[void]$form.ShowDialog()
} catch {
    $msg = $_.Exception.Message
    Write-LogFile "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ERRO FATAL: $msg`r`n$($_.ScriptStackTrace)"
    try {
        Add-Type -AssemblyName System.Windows.Forms
        [Windows.Forms.MessageBox]::Show("O Full Dive Tech v2 encontrou um erro e nao conseguiu abrir.`r`n`r`n$msg`r`n`r`nDetalhes salvos em:`r`n$script:LogPath", 'Full Dive Tech v2', 'OK', 'Error') | Out-Null
    } catch {}
    exit 1
}
