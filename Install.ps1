# Local upgrade for a Java Edition world. No changes to world NBT or player data.
[CmdletBinding()]
param(
    [string]$WorldPath = (Join-Path (Split-Path $PSScriptRoot -Parent) '.minecraft\versions\1.21.8\saves\survival'),
    [switch]$BackupOnly
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$WorldPath = (Get-Item -LiteralPath $WorldPath -ErrorAction Stop).FullName
$archiveName = 'DESDv4.0.1_ForMC1.21.8.zip'
$newArchive = Join-Path (Join-Path $PSScriptRoot 'runtime') $archiveName
$newScript = Join-Path $PSScriptRoot 'runtime\desd_score.sc'
$folder = Join-Path $WorldPath 'datapacks'
$targetArchive = Join-Path $folder $archiveName
$targetScript = Join-Path $WorldPath 'scripts\desd_score.sc'
$lockPath = Join-Path $WorldPath 'session.lock'
$backupRoot = Join-Path $PSScriptRoot 'backups'
if (-not (Test-Path -LiteralPath (Join-Path $WorldPath 'level.dat') -PathType Leaf) -or
    -not (Test-Path -LiteralPath $folder -PathType Container)) {
    throw '请选择已有的 Minecraft Java 世界目录。'
}
if ($PSScriptRoot.StartsWith($WorldPath + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw '请将发行目录放在世界外，以便备份旧文件。'
}
function Confirm-DesdHash([string]$FilePath, [string]$Expected) {
    if ((Get-FileHash -LiteralPath $FilePath -Algorithm SHA256).Hash -ne $Expected) {
        throw "文件校验失败 $FilePath"
    }
}

$release = @(
    [pscustomobject]@{ Source=$newArchive; Target=$targetArchive; Hash='a0e442cec3ff15530446637ae81f96a544be5be3c8e6e1a61ae8083510b68c31' }
    [pscustomobject]@{ Source=$newScript; Target=$targetScript; Hash='c5a1d0e7621e3888708910175b3aad8cb5f7232de0fc7996f85f2a769bd4aa1c' }
)
foreach ($item in $release) { Confirm-DesdHash $item.Source $item.Hash }
$lockHandle = $null
try {
    if (-not $BackupOnly -and (Test-Path -LiteralPath $lockPath)) {
        try {
            $lockHandle = [System.IO.File]::Open($lockPath, 'Open', 'Read', 'None')
            [void]$lockHandle.ReadByte()
        } catch {
            throw '世界仍在运行或被占用。请保存并退出到标题画面后再安装。未改动存档。'
        }
    }
    if ((Test-Path -LiteralPath $targetArchive) -and -not $BackupOnly) {
        foreach ($item in $release) { Confirm-DesdHash $item.Target $item.Hash }
        Write-Output "DESD v4.0.1 已安装且校验通过。"
        return
    }
    $backup = Join-Path $backupRoot ('survival-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    $toSave = @()
    # Accept older names and the pre-rename build of this version.
    foreach ($old in @('2.2.2', '3.0.0', '3.1.0', '4.0.1')) {
        $fileName = "desd_survival_datapack_1.21.8_v$old.zip"
        $relative = Join-Path 'datapacks' $fileName
        if (Test-Path -LiteralPath (Join-Path $WorldPath $relative) -PathType Leaf) { $toSave += $relative }
    }
    # Retire only previous DESD releases for this Minecraft version.
    $sameGame = '^DESDv(\d+\.\d+(?:\.\d+)?)_ForMC' + [regex]::Escape('1.21.8') + '\.zip$'
    foreach ($file in (Get-ChildItem -LiteralPath $folder -File -Filter 'DESDv*_ForMC*.zip')) {
        if ($file.Name -match $sameGame -and [version]$Matches[1] -lt [version]'4.0.1') {
            $toSave += Join-Path 'datapacks' $file.Name
        }
    }
    if (Test-Path -LiteralPath $targetScript -PathType Leaf) { $toSave += 'scripts\desd_score.sc' }
    if ($toSave.Count -eq 0) { throw '未找到适用的 DESD 旧版文件，请核对世界目录。' }
    foreach ($entry in $toSave) {
        $file = Join-Path $WorldPath $entry
        if ((Get-Item -LiteralPath $file).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "请先核对链接文件 $file"
        }
    }
    [void](New-Item -ItemType Directory -Path $backup)
    foreach ($sub in @('datapacks','scripts')) {
        [void](New-Item -ItemType Directory -Path (Join-Path $backup $sub))
    }
    Write-Output "备份目录 $backup"
    if ($BackupOnly) {
        foreach ($entry in $toSave) {
            $from = Join-Path $WorldPath $entry
            $to = Join-Path $backup $entry
            Copy-Item -LiteralPath $from -Destination $to
            Confirm-DesdHash $to (Get-FileHash -LiteralPath $from -Algorithm SHA256).Hash
        }
        Write-Output '已备份原始数据包及配套脚本。未改动存档。'
        return
    }
    $moved = @()
    $placed = @()
    try {
        foreach ($entry in $toSave) {
            $from = Join-Path $WorldPath $entry
            $to = Join-Path $backup $entry
            $before = (Get-FileHash -LiteralPath $from -Algorithm SHA256).Hash
            Move-Item -LiteralPath $from -Destination $to
            $moved += $entry
            Confirm-DesdHash $to $before
        }
        if (-not (Test-Path -LiteralPath (Join-Path $WorldPath 'scripts'))) {
            [void](New-Item -ItemType Directory -Path (Join-Path $WorldPath 'scripts'))
        }
        foreach ($item in $release) {
            if (Test-Path -LiteralPath $item.Target) { throw "目标已存在 $($item.Target)" }
            $placed += $item.Target
            Copy-Item -LiteralPath $item.Source -Destination $item.Target
            Confirm-DesdHash $item.Target $item.Hash
        }
    } catch {
        $failure = $_
        foreach ($file in $placed) {
            if (Test-Path -LiteralPath $file -PathType Leaf) {
                Move-Item -LiteralPath $file -Destination (Join-Path $backup ('failed-' + (Split-Path $file -Leaf)))
            }
        }
        foreach ($entry in $moved) {
            Move-Item -LiteralPath (Join-Path $backup $entry) -Destination (Join-Path $WorldPath $entry)
        }
        throw $failure
    }
    Write-Output "已安装并校验 DESD v4.0.1。进入游戏后用 /trigger desd.menu set 93 查看轮播。"
} finally {
    if ($null -ne $lockHandle) { $lockHandle.Dispose() }
}
