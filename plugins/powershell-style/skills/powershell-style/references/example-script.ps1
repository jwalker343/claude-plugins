[CmdletBinding()]
param(
    [string]$Path,
    [int]$Top = 10
)

#=============================================================================#
#                               CONFIGURATION                                 #
#=============================================================================#

$script:ExcludedFilePatterns = @('*.tmp', '*.bak')
$script:ReportProperties     = @('FullName', 'Length', 'LastWriteTime')
$script:ReportOutputPath     = './file-report.json'

#=============================================================================#
#                                 FUNCTIONS                                   #
#=============================================================================#

function Get-ScanFile {
    param(
        [string]$FolderPath
    )

    $ChildItemParams = @{
        Path        = $FolderPath
        File        = $true
        Recurse     = $true
        Exclude     = $script:ExcludedFilePatterns
        ErrorAction = 'Stop'
    }

    try {
        Get-ChildItem @ChildItemParams
    }
    catch {
        throw "Failed to scan '$FolderPath': $($_.Exception.Message)"
    }
}

function Get-LargestFile {
    param(
        [System.IO.FileInfo[]]$Files,
        [int]$Count = 10
    )

    $Files | Sort-Object -Property Length -Descending | Select-Object -First $Count
}

function Get-SmallestFile {
    param(
        [System.IO.FileInfo[]]$Files,
        [int]$Count = 10
    )

    $Files | Sort-Object -Property Length | Select-Object -First $Count
}

function New-FileReport {
    param(
        [string]$FolderPath,
        [System.IO.FileInfo[]]$AllFiles,
        [System.IO.FileInfo[]]$LargestFiles,
        [System.IO.FileInfo[]]$SmallestFiles
    )

    [PSCustomObject]@{
        FolderPath    = $FolderPath
        FileCount     = $AllFiles.Count
        TotalBytes    = ($AllFiles | Measure-Object -Property Length -Sum).Sum
        LargestFiles  = $LargestFiles | Select-Object -Property $script:ReportProperties
        SmallestFiles = $SmallestFiles | Select-Object -Property $script:ReportProperties
    }
}

function Export-FileReport {
    param(
        [PSCustomObject]$Report
    )

    $Report |
        ConvertTo-Json -Depth 3 |
        Set-Content -Path $script:ReportOutputPath -Encoding utf8 -ErrorAction Stop
}

#=============================================================================#
#                              MAIN EXECUTION                                 #
#=============================================================================#

function Invoke-FileReport {
    param(
        [string]$FolderPath,
        [int]$Count = 10
    )

    $ErrorActionPreference = 'Stop'

    Write-Verbose "Step 1 of 5: scanning $FolderPath"
    $AllFiles = Get-ScanFile -FolderPath $FolderPath

    if (-not $AllFiles) {
        Write-Warning "No files found under '$FolderPath'"
        return
    }

    Write-Verbose "Step 2 of 5: finding the $Count largest files"
    $LargestFiles = Get-LargestFile -Files $AllFiles -Count $Count

    Write-Verbose "Step 3 of 5: finding the $Count smallest files"
    $SmallestFiles = Get-SmallestFile -Files $AllFiles -Count $Count

    Write-Verbose "Step 4 of 5: building the report"
    $ReportParams = @{
        FolderPath    = $FolderPath
        AllFiles      = $AllFiles
        LargestFiles  = $LargestFiles
        SmallestFiles = $SmallestFiles
    }
    $Report = New-FileReport @ReportParams

    Write-Verbose "Step 5 of 5: saving the report to $script:ReportOutputPath"
    Export-FileReport -Report $Report

    $Report
}

Invoke-FileReport -FolderPath $Path -Count $Top
