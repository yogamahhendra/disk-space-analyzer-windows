[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$Path = (Get-Location),
    
    [Parameter(Mandatory=$false)]
    [int]$TopCount = 10,
    
    [Parameter(Mandatory=$false)]
    [switch]$IncludeSubfolders,
    
    [Parameter(Mandatory=$false)]
    [switch]$ShowHidden
)

function Get-FolderSize {
    param([string]$FolderPath)
    
    try {
        $size = Get-ChildItem -Path $FolderPath -Recurse -File -Force -ErrorAction SilentlyContinue |
                Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue |
                Select-Object -ExpandProperty Sum
        
        if ($null -eq $size) { $size = 0 }
        return $size
    }
    catch {
        return 0
    }
}

function Format-FileSize {
    param([long]$Size)
    
    if ($Size -ge 1TB) {
        return "{0:N2} TB" -f ($Size / 1TB)
    }
    elseif ($Size -ge 1GB) {
        return "{0:N2} GB" -f ($Size / 1GB)
    }
    elseif ($Size -ge 1MB) {
        return "{0:N2} MB" -f ($Size / 1MB)
    }
    elseif ($Size -ge 1KB) {
        return "{0:N2} KB" -f ($Size / 1KB)
    }
    else {
        return "{0:N0} Bytes" -f $Size
    }
}

function Get-VolumeInfo {
    param([string]$DriveLetter)
    
    try {
        $drive = Get-PSDrive -Name $DriveLetter -ErrorAction SilentlyContinue
        if ($drive) {
            return [PSCustomObject]@{
                TotalSize = $drive.Used + $drive.Free
                UsedSpace = $drive.Used
                FreeSpace = $drive.Free
            }
        }
    }
    catch {
        return $null
    }
}

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "WARNING: Script is not running as Administrator!" -ForegroundColor Yellow
    Write-Host "   Some system folders may not be detected (System Volume Information, `$Recycle.Bin, etc)" -ForegroundColor Yellow
    Write-Host "   For more accurate results, run PowerShell as Administrator" -ForegroundColor Yellow
    Write-Host ""
}

# Validate path
if (-not (Test-Path $Path)) {
    Write-Error "Path '$Path' not found!"
    exit 1
}

$Path = (Resolve-Path $Path).Path

Write-Host ""
Write-Host ("=" * 100) -ForegroundColor Cyan
Write-Host "DISK SPACE ANALYZER - ENHANCED VERSION" -ForegroundColor Cyan
Write-Host ("=" * 100) -ForegroundColor Cyan
Write-Host ""
Write-Host "Analyzing: $Path" -ForegroundColor White

# Get volume info if analyzing drive root
$volumeInfo = $null
if ($Path -match '^[A-Z]:\\?$') {
    $driveLetter = $Path.Substring(0,1)
    $volumeInfo = Get-VolumeInfo -DriveLetter $driveLetter
    
    if ($volumeInfo) {
        Write-Host ""
        Write-Host "DRIVE INFORMATION:" -ForegroundColor Green
        $totalSize = Format-FileSize -Size $volumeInfo.TotalSize
        Write-Host "   Total Capacity   : $totalSize" -ForegroundColor White
        
        $usedSize = Format-FileSize -Size $volumeInfo.UsedSpace
        $usedPercent = [math]::Round(($volumeInfo.UsedSpace / $volumeInfo.TotalSize) * 100, 2)
        Write-Host "   Used Space       : $usedSize ($usedPercent%)" -ForegroundColor Yellow
        
        $freeSize = Format-FileSize -Size $volumeInfo.FreeSpace
        $freePercent = [math]::Round(($volumeInfo.FreeSpace / $volumeInfo.TotalSize) * 100, 2)
        Write-Host "   Free Space       : $freeSize ($freePercent%)" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "Please wait, scanning in progress..." -ForegroundColor Yellow
Write-Host ""

# === SCAN FILES IN ROOT DIRECTORY ===
Write-Host "Scanning files in root directory..." -ForegroundColor Cyan
$rootFiles = Get-ChildItem -Path $Path -File -Force -ErrorAction SilentlyContinue
$rootFilesSize = ($rootFiles | Measure-Object -Property Length -Sum).Sum
if ($null -eq $rootFilesSize) { $rootFilesSize = 0 }

$rootFilesList = @()
foreach ($file in $rootFiles | Sort-Object Length -Descending | Select-Object -First 20) {
    $fileName = $file.Name
    if ($file.Attributes -match "Hidden") { $fileName += " [H]" }
    if ($file.Attributes -match "System") { $fileName += " [S]" }
    
    $rootFilesList += [PSCustomObject]@{
        FileName = $fileName
        Size = $file.Length
        SizeFormatted = Format-FileSize -Size $file.Length
    }
}

# === SCAN FOLDERS ===
Write-Host "Scanning folders..." -ForegroundColor Cyan

$folderParams = @{
    Path = $Path
    Directory = $true
    Force = $true
    ErrorAction = 'SilentlyContinue'
}

if ($IncludeSubfolders) {
    $folderParams.Add('Recurse', $true)
}

$folders = Get-ChildItem @folderParams

# Calculate size of each folder
$folderSizes = @()
$counter = 0
$totalFolders = $folders.Count

foreach ($folder in $folders) {
    $counter++
    $progressPercent = [math]::Round(($counter / $totalFolders) * 100, 0)
    Write-Progress -Activity "Analyzing folders" -Status "Progress: $counter/$totalFolders - $($folder.Name)" -PercentComplete $progressPercent
    
    $size = Get-FolderSize -FolderPath $folder.FullName
    
    $isHidden = $folder.Attributes -match "Hidden"
    $isSystem = $folder.Attributes -match "System"
    
    $folderName = $folder.Name
    if ($isHidden) { $folderName += " [Hidden]" }
    if ($isSystem) { $folderName += " [System]" }
    
    $folderSizes += [PSCustomObject]@{
        FolderName = $folderName
        FullPath   = $folder.FullPath
        SizeBytes  = $size
        SizeFormatted = Format-FileSize -Size $size
        Hidden = $isHidden
        System = $isSystem
    }
}

Write-Progress -Activity "Analyzing folders" -Completed

# Filter results if ShowHidden is not set
$displayFolders = $folderSizes
if (-not $ShowHidden) {
    $hiddenCount = ($folderSizes | Where-Object { $_.Hidden -or $_.System }).Count
    if ($hiddenCount -gt 0) {
        Write-Host ""
        Write-Host "$hiddenCount hidden/system folders detected. Use -ShowHidden to view them" -ForegroundColor Yellow
    }
}

# Calculate totals
$totalFoldersSize = ($folderSizes | Measure-Object -Property SizeBytes -Sum).Sum
$totalScanned = $totalFoldersSize + $rootFilesSize

# === DISPLAY ROOT FILES ===
if ($rootFilesList.Count -gt 0) {
    Write-Host ""
    Write-Host ("=" * 100) -ForegroundColor Green
    Write-Host "FILES IN ROOT DIRECTORY (Top 20)" -ForegroundColor Green
    Write-Host ("=" * 100) -ForegroundColor Green
    Write-Host ""
    
    $rootFilesList | Format-Table -AutoSize @{
        Label = "No"
        Expression = { $rootFilesList.IndexOf($_) + 1 }
        Width = 4
    }, @{
        Label = "File Name"
        Expression = { $_.FileName }
        Width = 50
    }, @{
        Label = "Size"
        Expression = { $_.SizeFormatted }
        Width = 15
        Align = "Right"
    }
    
    $rootSizeText = Format-FileSize -Size $rootFilesSize
    Write-Host "Total size of files in root: $rootSizeText" -ForegroundColor Cyan
    Write-Host ""
}

# === DISPLAY FOLDERS ===
Write-Host ("=" * 100) -ForegroundColor Green
Write-Host "TOP $TopCount LARGEST FOLDERS" -ForegroundColor Green
Write-Host ("=" * 100) -ForegroundColor Green
Write-Host ""

$results = $displayFolders | Sort-Object SizeBytes -Descending | Select-Object -First $TopCount

$results | Format-Table -AutoSize @{
    Label = "No"
    Expression = { $results.IndexOf($_) + 1 }
    Width = 4
}, @{
    Label = "Folder Name"
    Expression = { $_.FolderName }
    Width = 45
}, @{
    Label = "Size"
    Expression = { $_.SizeFormatted }
    Width = 15
    Align = "Right"
}, @{
    Label = "Full Path"
    Expression = { $_.FullPath }
}

# === SUMMARY ===
Write-Host ("=" * 100) -ForegroundColor Magenta
Write-Host "SUMMARY" -ForegroundColor Magenta
Write-Host ("=" * 100) -ForegroundColor Magenta
Write-Host ""

Write-Host "Total successfully scanned:" -ForegroundColor White
$rootSizeFormatted = Format-FileSize -Size $rootFilesSize
Write-Host "  Files in root directory  : $rootSizeFormatted ($($rootFiles.Count) files)" -ForegroundColor Cyan
$foldersSizeFormatted = Format-FileSize -Size $totalFoldersSize
Write-Host "  All folders              : $foldersSizeFormatted ($($folderSizes.Count) folders)" -ForegroundColor Cyan
$totalScannedFormatted = Format-FileSize -Size $totalScanned
Write-Host "  Total overall            : $totalScannedFormatted" -ForegroundColor Green

# Show unaccounted space if volume info available
if ($volumeInfo) {
    Write-Host ""
    Write-Host "Comparison with Drive:" -ForegroundColor White
    $usedSpaceFormatted = Format-FileSize -Size $volumeInfo.UsedSpace
    Write-Host "  Used space (by OS)       : $usedSpaceFormatted" -ForegroundColor Yellow
    $scannedFormatted = Format-FileSize -Size $totalScanned
    Write-Host "  Scanned by script        : $scannedFormatted" -ForegroundColor Cyan
    
    $unaccountedSpace = $volumeInfo.UsedSpace - $totalScanned
    $percentUnaccounted = [math]::Round(($unaccountedSpace / $volumeInfo.UsedSpace) * 100, 2)
    $unaccountedFormatted = Format-FileSize -Size $unaccountedSpace
    Write-Host "  Unaccounted space        : $unaccountedFormatted ($percentUnaccounted%)" -ForegroundColor Red
    
    if ($unaccountedSpace -gt 10GB) {
        Write-Host ""
        Write-Host "POSSIBLE CAUSES OF MISSING SPACE:" -ForegroundColor Yellow
        Write-Host "  System Restore / Shadow Copies (System Volume Information)" -ForegroundColor White
        Write-Host "  Full Recycle Bin (`$Recycle.Bin)" -ForegroundColor White
        Write-Host "  Page file / Hibernation file (pagefile.sys, hiberfil.sys, swapfile.sys)" -ForegroundColor White
        Write-Host "  Other system folders requiring admin privilege" -ForegroundColor White
        Write-Host "  Windows Update cache (C:\Windows\SoftwareDistribution)" -ForegroundColor White
        
        if (-not $isAdmin) {
            Write-Host ""
            Write-Host "TIP: Run script as Administrator for more accurate results!" -ForegroundColor Green
        }
    }
}

# Show system/hidden folder stats
$systemFolders = $folderSizes | Where-Object { $_.Hidden -or $_.System }
if ($systemFolders.Count -gt 0) {
    $systemSize = ($systemFolders | Measure-Object -Property SizeBytes -Sum).Sum
    Write-Host ""
    Write-Host "Hidden/System folders detected:" -ForegroundColor White
    Write-Host "  Count                    : $($systemFolders.Count) folders" -ForegroundColor Cyan
    $systemSizeFormatted = Format-FileSize -Size $systemSize
    Write-Host "  Total size               : $systemSizeFormatted" -ForegroundColor Cyan
    
    if (-not $ShowHidden) {
        Write-Host ""
        Write-Host "Use -ShowHidden parameter to view hidden folder details" -ForegroundColor Yellow
    } else {
        Write-Host ""
        Write-Host "Top 5 largest System/Hidden folders:" -ForegroundColor White
        $systemFolders | Sort-Object SizeBytes -Descending | Select-Object -First 5 | ForEach-Object {
            $folderSizeFormatted = Format-FileSize -Size $_.SizeBytes
            Write-Host "  $($_.FolderName): $folderSizeFormatted" -ForegroundColor Gray
        }
    }
}

Write-Host ""
Write-Host ("=" * 100) -ForegroundColor Magenta
Write-Host ""
