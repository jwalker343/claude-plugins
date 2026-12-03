[CmdletBinding()]
param(
    [string[]]$ComputerName = @('SERVER01', 'SERVER02'),
    [string]$ServiceName = 'Spooler',
    [ValidateSet('Disabled', 'Manual', 'Automatic')]
    [string]$StartupType = 'Disabled',
    [switch]$Apply
)

#=============================================================================#
#                               CONFIGURATION                                 #
#=============================================================================#

$CsvFolder = $PSScriptRoot
$CsvPrefix = 'ServiceStartup'

#=============================================================================#
#                                 FUNCTIONS                                   #
#=============================================================================#

function Write-Log {
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Message,
        [ValidateSet('Info', 'Warning', 'Error', 'Success', 'Debug')]
        [string]$Level = 'Info'
    )

    $colors = @{
        Info    = 'White'
        Warning = 'Yellow'
        Error   = 'Red'
        Success = 'Green'
        Debug   = 'Gray'
    }
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $levelTag  = "[$($Level.ToUpper())]".PadRight(9)

    Write-Host "[$timestamp] $levelTag $Message" -ForegroundColor $colors[$Level]
}

function Get-RemoteServiceStartup {
    param(
        [string]$ServerName,
        [string]$ServiceName
    )

    $invokeParams = @{
        ComputerName = $ServerName
        ArgumentList = $ServiceName
        ErrorAction  = 'Stop'
        ScriptBlock  = {
            param($name)
            Get-Service -Name $name -ErrorAction Stop
        }
    }
    Invoke-Command @invokeParams
}

function Set-RemoteServiceStartup {
    param(
        [string]$ServerName,
        [string]$ServiceName,
        [string]$StartupType
    )

    $invokeParams = @{
        ComputerName = $ServerName
        ArgumentList = $ServiceName, $StartupType
        ErrorAction  = 'Stop'
        ScriptBlock  = {
            param($name, $type)
            Set-Service -Name $name -StartupType $type -ErrorAction Stop
        }
    }
    Invoke-Command @invokeParams
}

function Update-ServerStartup {
    param(
        [string]$ServerName,
        [string]$ServiceName,
        [string]$StartupType,
        [bool]$Apply
    )

    $row = [PSCustomObject]@{
        ServerName     = $ServerName
        ServiceName    = $ServiceName
        CurrentStartup = $null
        TargetStartup  = $StartupType
        Status         = $null
        Detail         = $null
    }

    try {
        $service = Get-RemoteServiceStartup -ServerName $ServerName -ServiceName $ServiceName
    }
    catch {
        Write-Log "[$ServerName] Could not read '$ServiceName': $($_.Exception.Message)" -Level Error
        $row.Status = 'ERROR'
        $row.Detail = $_.Exception.Message
        return $row
    }

    $row.CurrentStartup = [string]$service.StartType

    if ($row.CurrentStartup -eq $StartupType) {
        Write-Log "[$ServerName] Already $StartupType"
        $row.Status = 'NO CHANGE'
        return $row
    }

    if (-not $Apply) {
        Write-Log "[$ServerName] Would change $($row.CurrentStartup) -> $StartupType"
        $row.Status = 'WOULD CHANGE'
        return $row
    }

    try {
        Set-RemoteServiceStartup -ServerName $ServerName -ServiceName $ServiceName -StartupType $StartupType
        Write-Log "[$ServerName] Changed $($row.CurrentStartup) -> $StartupType" -Level Success
        $row.Status = 'CHANGED'
    }
    catch {
        Write-Log "[$ServerName] Change failed: $($_.Exception.Message)" -Level Error
        $row.Status = 'ERROR'
        $row.Detail = $_.Exception.Message
    }

    $row
}

function Export-ResultCsv {
    param(
        [PSCustomObject[]]$Rows
    )

    $fileName = '{0}-{1:yyyyMMdd-HHmmss}.csv' -f $CsvPrefix, (Get-Date)
    $csvPath  = Join-Path -Path $CsvFolder -ChildPath $fileName

    $Rows | Export-Csv -Path $csvPath -NoTypeInformation
    $csvPath
}

#=============================================================================#
#                              MAIN EXECUTION                                 #
#=============================================================================#

function Invoke-ServiceStartupChange {
    $ErrorActionPreference = 'Stop'

    if ($Apply) {
        $mode = 'APPLY'
    }
    else {
        $mode = 'REPORT (use -Apply to make changes)'
    }
    Write-Log "$mode - set '$ServiceName' to $StartupType on $($ComputerName.Count) server(s)"

    $rows = foreach ($serverName in $ComputerName) {
        $updateParams = @{
            ServerName  = $serverName
            ServiceName = $ServiceName
            StartupType = $StartupType
            Apply       = [bool]$Apply
        }
        Update-ServerStartup @updateParams
    }

    $rows | Sort-Object -Property ServerName | Format-Table -AutoSize | Out-Host

    $csvPath = Export-ResultCsv -Rows $rows
    Write-Log "Results saved to $csvPath" -Level Success

    $failedRows = @($rows | Where-Object -Property Status -EQ 'ERROR')
    if ($failedRows.Count -gt 0) {
        Write-Log "$($failedRows.Count) server(s) failed; see the CSV for details" -Level Warning
    }
}

Invoke-ServiceStartupChange
