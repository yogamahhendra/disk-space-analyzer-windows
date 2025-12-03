# Disk Space Analyzer - PowerShell Scripts

Collection of PowerShell scripts to analyze and display the largest folders in a specified directory.

## 📦 Available Scripts

### 1. **Get-LargestFolders.ps1** (Basic Version)
Simple script for quick analysis of the largest folders.

### 2. **Get-LargestFolders-Enhanced.ps1** (Enhanced Version) ⭐ **RECOMMENDED**
Comprehensive script with advanced features for in-depth analysis.

## 📋 Description

These scripts help you identify which folders are consuming the most space on your drive. Useful for:
- Cleaning up a full disk
- Identifying folders that need to be backed up or archived
- Storage usage audit
- Finding folders with uncontrolled growth
- Analyzing "missing" or hidden space

## ✨ Features

### Basic Version (Get-LargestFolders.ps1)
- ✅ Calculate total size of each folder (including all subfolders and files)
- ✅ Automatic size formatting (Bytes, KB, MB, GB, TB)
- ✅ Progress bar for tracking scan process
- ✅ Results displayed in neat, structured tables
- ✅ Flexible parameters for various needs
- ✅ Error handling for inaccessible folders
- ✅ Automatic sorting from largest to smallest

### Enhanced Version (Get-LargestFolders-Enhanced.ps1) ⭐
All Basic features + additional:
- ✅ **Detect files in root directory** (pagefile.sys, hiberfil.sys, etc.)
- ✅ **Scan hidden & system folders** with `-ShowHidden` parameter
- ✅ **Complete drive information** (total, used, free space with percentages)
- ✅ **Missing space analysis** - compare actual vs scanned space
- ✅ **Admin privilege detection** with warning
- ✅ **Detailed summary** with complete breakdown
- ✅ **Suggestions** for possible causes of missing space
- ✅ **Color-coded output** for better readability

## 🚀 Usage

### Basic Version (Get-LargestFolders.ps1)

```powershell
# Check top 10 largest folders in current directory
.\Get-LargestFolders.ps1

# Check largest folders in a specific path
.\Get-LargestFolders.ps1 -Path "C:\Users"

# Display top 20 largest folders
.\Get-LargestFolders.ps1 -Path "D:\Data" -TopCount 20

# Include all subfolders recursively
.\Get-LargestFolders.ps1 -Path "C:\Program Files" -IncludeSubfolders
```

### Enhanced Version (Get-LargestFolders-Enhanced.ps1) ⭐ **RECOMMENDED**

```powershell
# Basic usage - analyze C: drive
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\" -TopCount 20

# Show hidden/system folders (like $Recycle.Bin, System Volume Information)
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\" -TopCount 20 -ShowHidden

# RECOMMENDED: Run as Administrator for most accurate results
# Right-click PowerShell → Run as Administrator, then:
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\" -TopCount 30 -ShowHidden

# Analyze specific folder with details
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\Users" -TopCount 15 -ShowHidden

# Deep scan with subfolders
.\Get-LargestFolders-Enhanced.ps1 -Path "D:\Projects" -TopCount 20 -IncludeSubfolders
```

## 📖 Parameters

### Basic Version
| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `-Path` | String | No | Current Directory | Path of directory to analyze |
| `-TopCount` | Integer | No | 10 | Number of largest folders to display |
| `-IncludeSubfolders` | Switch | No | False | Scan all subfolders recursively |

### Enhanced Version
| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `-Path` | String | No | Current Directory | Path of directory to analyze |
| `-TopCount` | Integer | No | 10 | Number of largest folders to display |
| `-IncludeSubfolders` | Switch | No | False | Scan all subfolders recursively |
| `-ShowHidden` | Switch | No | False | **NEW!** Display hidden/system folders in results |

## 💡 Example Output

### Basic Version Output
```
Analyzing folders in: C:\Users\John\Documents
Please wait, this may take a while...

====================================================================================================
TOP 10 LARGEST FOLDERS
====================================================================================================

No   Folder Name                              Size            Full Path
--   -----------                              ----            ---------
1    Projects                                 45.67 GB        C:\Users\John\Documents\Projects
2    Videos                                   23.45 GB        C:\Users\John\Documents\Videos
3    Photos                                   12.34 GB        C:\Users\John\Documents\Photos
...

Total size of all analyzed folders: 102.34 GB
Total folders analyzed: 25
```

### Enhanced Version Output ⭐
```
====================================================================================================
DISK SPACE ANALYZER - ENHANCED VERSION
====================================================================================================

Analyzing: C:\

DRIVE INFORMATION:
   Total Capacity   : 476.10 GB
   Used Space       : 332.91 GB (69.92%)
   Free Space       : 143.19 GB (30.08%)

====================================================================================================
FILES IN ROOT DIRECTORY (Top 20)
====================================================================================================

No File Name                      Size
-- ---------                      ----
 1 pagefile.sys [H] [S]       24.00 GB
 2 hiberfil.sys [H] [S]       12.71 GB
 3 swapfile.sys [H] [S]       16.00 MB

Total size of files in root: 36.73 GB

====================================================================================================
TOP 20 LARGEST FOLDERS
====================================================================================================

No Folder Name                       Size     Full Path
-- -----------                       ----     ---------
 1 Program Files                   81.00 GB   C:\Program Files
 2 Users                           62.12 GB   C:\Users
 3 laragon                         40.64 GB   C:\laragon
 4 Windows                         34.17 GB   C:\Windows
...

====================================================================================================
SUMMARY
====================================================================================================

Total successfully scanned:
  Files in root directory  : 36.73 GB (8 files)
  All folders              : 293.54 GB (24 folders)
  Total overall            : 330.27 GB

Comparison with Drive:
  Used space (by OS)       : 332.91 GB
  Scanned by script        : 330.27 GB
  Unaccounted space        : 2.64 GB (0.79%)  ✅ 99.21% accuracy!

Hidden/System folders detected:
  Count                    : 6 folders
  Total size               : 6.83 GB
```

## ⚠️ Important Notes

1. **Execution Time**: Scanning process can take time depending on:
   - Number of folders and files
   - Total data size
   - Disk speed (HDD slower than SSD)
   - Using `-IncludeSubfolders` parameter

2. **Permissions**: Script will skip folders that cannot be accessed (access denied) and continue to the next folder.

3. **Performance**: For scanning very large folders (like C:\), recommended to:
   - Don't use `-IncludeSubfolders` unless needed
   - Target more specific paths
   - Run when computer is not busy

## 🔧 Requirements

- Windows PowerShell 5.1 or higher
- PowerShell Core 7.x (compatible)
- Read access to folders to be analyzed
- **Administrator privilege** (recommended for Enhanced version for maximum results)

## 📝 Tips & Tricks

### Analyze Full Disk Space (Enhanced Version - RECOMMENDED):
```powershell
# Run as Administrator for best results
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\" -TopCount 30 -ShowHidden
```

### Find Large Folders on C: Drive:
```powershell
# Basic version
.\Get-LargestFolders.ps1 -Path "C:\" -TopCount 15

# Enhanced version (more detailed)
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\" -TopCount 20 -ShowHidden
```

### Analyze User Profile:
```powershell
.\Get-LargestFolders-Enhanced.ps1 -Path "$env:USERPROFILE" -TopCount 20
```

### Export Results to File:
```powershell
.\Get-LargestFolders-Enhanced.ps1 -Path "D:\Data" -TopCount 50 | Out-File "folder-analysis.txt"
```

### Find Folders That Need Cleanup:
```powershell
# Check Downloads folder
.\Get-LargestFolders-Enhanced.ps1 -Path "$env:USERPROFILE\Downloads" -TopCount 10

# Check Windows temp
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\Windows\Temp" -TopCount 10
```

## 🐛 Troubleshooting

**Q: Script is running very slowly**  
A: This is normal for folders with many files. Use more specific paths or avoid `-IncludeSubfolders`.

**Q: Some folders don't appear or results are inaccurate**  
A: **Solution:** Run PowerShell as Administrator. Enhanced version will provide a warning if not running as admin.

**Q: Size is not accurate**  
A: Make sure no other processes are writing to that folder while the script is running.

**Q: Used space doesn't match scan results**  
A: Use **Enhanced Version** for more detailed analysis. The script will display:
- Files in root directory (pagefile.sys, hiberfil.sys)
- Hidden/system folders
- Unaccounted space with possible causes

**Q: Want the most accurate results**  
A: Use Enhanced version with full parameters:
```powershell
# Run PowerShell as Administrator, then:
.\Get-LargestFolders-Enhanced.ps1 -Path "C:\" -TopCount 50 -ShowHidden
```

## 🎯 When to Use Which Version?

### Use **Basic Version** if:
- ✅ Need quick folder analysis in regular directories
- ✅ Don't need details about system files
- ✅ Want a simple and straightforward script

### Use **Enhanced Version** if: ⭐
- ✅ Analyzing a nearly full disk
- ✅ Want to know where space is "missing"
- ✅ Need to detect system & hidden folders
- ✅ Need complete drive information with percentages
- ✅ Want cleanup suggestions
- ✅ **Drive level analysis (C:\, D:\, etc)**

## 📄 License

Free to use and modify for personal and commercial purposes.

## 👤 Author

Created with ❤️ for efficient disk space management

---

**Last Updated**: December 2025  
**Scripts**: Get-LargestFolders.ps1 (Basic) | Get-LargestFolders-Enhanced.ps1 (Advanced)
