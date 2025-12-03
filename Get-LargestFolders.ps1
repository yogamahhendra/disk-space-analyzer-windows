param(
    [Parameter(Mandatory=$false)]
    [string]$Path = (Get-Location),
    
    [Parameter(Mandatory=$false)]
    [int]$TopCount = 10,
    
    [Parameter(Mandatory=$false)]
    [switch]$IncludeSubfolders
)

function Get-FolderSize {
    param(
        [string]$FolderPath
    )
    
    try {
        $size = Get-ChildItem -Path $FolderPath -Recurse -File -ErrorAction SilentlyContinue |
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

# Validate path
if (-not (Test-Path $Path)) {
    Write-Error "Path '$Path' not found!"
    exit 1
}

Write-Host "`nAnalyzing folders in: $Path" -ForegroundColor Cyan
Write-Host "Please wait, this may take a while...`n" -ForegroundColor Yellow

# Get all folders
$folders = Get-ChildItem -Path $Path -Directory -ErrorAction SilentlyContinue

if ($IncludeSubfolders) {
    $folders = Get-ChildItem -Path $Path -Directory -Recurse -ErrorAction SilentlyContinue
}

# Calculate size of each folder
$folderSizes = @()
$counter = 0
$totalFolders = $folders.Count

foreach ($folder in $folders) {
    $counter++
    Write-Progress -Activity "Analyzing folders" -Status "Progress: $counter/$totalFolders" -PercentComplete (($counter / $totalFolders) * 100)
    
    $size = Get-FolderSize -FolderPath $folder.FullName
    
    $folderSizes += [PSCustomObject]@{
        FolderName = $folder.Name
        FullPath   = $folder.FullName
        SizeBytes  = $size
        SizeFormatted = Format-FileSize -Size $size
    }
}

Write-Progress -Activity "Analyzing folders" -Completed

# Sort and display results
$results = $folderSizes | Sort-Object SizeBytes -Descending | Select-Object -First $TopCount

Write-Host "=" * 100 -ForegroundColor Green
Write-Host "TOP $TopCount LARGEST FOLDERS" -ForegroundColor Green
Write-Host "=" * 100 -ForegroundColor Green
Write-Host ""

$results | Format-Table -AutoSize @{
    Label = "No"
    Expression = { $results.IndexOf($_) + 1 }
    Width = 4
}, @{
    Label = "Folder Name"
    Expression = { $_.FolderName }
    Width = 40
}, @{
    Label = "Size"
    Expression = { $_.SizeFormatted }
    Width = 15
    Align = "Right"
}, @{
    Label = "Full Path"
    Expression = { $_.FullPath }
}

# Display totals
$totalSize = ($folderSizes | Measure-Object -Property SizeBytes -Sum).Sum
Write-Host "`nTotal size of all analyzed folders: $(Format-FileSize -Size $totalSize)" -ForegroundColor Cyan
Write-Host "Total folders analyzed: $($folderSizes.Count)" -ForegroundColor Cyan
Write-Host ""
