---
name: powershell-style
description: "Use when writing, editing, refactoring or reviewing a PowerShell script (.ps1) or snippet, even if style isn't mentioned. Covers layout, naming and casing, the Write-Log helper, report-by-default with -Apply, parameter validation and output. Not for modules (.psm1, .psd1) or PS 5.1-vs-7 compatibility."
---

# PowerShell style

Follow these rules for any PowerShell script you write or change. They are written for
standalone `.ps1` scripts; for modules (`.psm1`, `.psd1`) follow the user's lead instead.
When editing an existing file that consistently breaks a rule, match the file unless the
user asks for a cleanup, and mention the mismatch in one line.

For a complete script that follows every rule, see
[references/example-script.ps1](references/example-script.ps1). Read it before writing a
new script from scratch.

<!--
  HOW TO ADD A RULE
  - One rule per bullet or short subsection.
  - Give the reason ("because ...") so Claude can handle edge cases.
  - Add a short Do / Don't code pair when the rule is about how code looks.
  - Keep this file under ~300 lines; push long examples into references/.
  - Keep references/example-script.ps1 in step with any rule you change; Claude copies
    the example more faithfully than it follows the prose.
-->

## Structure

- Start every script with `[CmdletBinding()]` and a `param()` block, because it gives the
  script `-Verbose`, and that flows down to every function it calls.
- Don't write comment-based help (`.SYNOPSIS`, `.DESCRIPTION`, `.EXAMPLE`) unless the user
  asks for it or says the script will be shared as a reusable tool.
- After `param()`, split the script into three sections, in this order, each opened by a
  banner header, because a reader can jump straight to settings, helpers or the entry point:
  1. `CONFIGURATION`: the script-level settings.
  2. `FUNCTIONS`: the helper functions, one per step.
  3. `MAIN EXECUTION`: the entry-point `Invoke-*` function and the single call to it.

  Each banner is 79 characters wide, with the title centered in capitals and a blank line
  after it:
  ```powershell
  #=============================================================================#
  #                               CONFIGURATION                                 #
  #=============================================================================#
  ```
- Script-level settings go in `CONFIGURATION` as PascalCase variables (no `$script:`
  prefix needed). Functions read them directly.
- Treat script-level settings as read-only. Functions never assign to them, because a
  setting that any function can change hides where a value really came from.
- All script logic lives inside functions. The only top-level code is the single call to
  the `Invoke-*` entry point at the very bottom, which starts the script. The entry point
  takes no parameters; it reads the script's `param()` values directly.

## Functions

- Stack parameters in a `param()` block one per line, with no blank lines between them.
- Give functions a plain `param()` block, without `[CmdletBinding()]`, because `-Verbose`
  already reaches plain functions from the script.

## Parameters and validation

- Give a parameter a sensible default whenever one exists (a default server list, a
  default service name) so the script runs with no arguments.
- Use `[ValidateSet()]` when a parameter has a short, fixed list of valid values, because
  it documents the choices and gives tab completion.
- Use `[Parameter(Mandatory)]` only when there is no sensible default and the script
  can't run without the value.
- Don't add other `Validate*` attributes (`ValidateRange`, `ValidateNotNullOrEmpty`,
  `ValidatePattern`) unless the user asks, and never put logic in `[ValidateScript()]`,
  because validation code is hard to read and its error messages are poor.

Do:
```powershell
param(
    [string[]]$ComputerName = @('SERVER01', 'SERVER02'),
    [ValidateSet('East', 'West', 'Both')]
    [string]$Region = 'Both',
    [switch]$Apply
)
```
Don't:
```powershell
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()]
    [string[]]$ComputerName,
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Container })]
    [string]$OutputPath
)
```

## Making changes: report by default, `-Apply` to change

Any script that changes something (writes, deletes, moves, restarts, installs) runs in
report mode by default and changes nothing until it gets `-Apply`. Forgetting the switch
then produces a report instead of a change.

- Add a `[switch]$Apply` parameter. Don't use `SupportsShouldProcess` / `-WhatIf`, because
  it fails open (forget `-WhatIf` and it acts) and doesn't reach into `Invoke-Command`
  script blocks or external tools.
- Don't add a `Read-Host` "are you sure?" prompt. `-Apply` is the confirmation.
- Report mode still runs every real read, so the report is accurate. Only the change
  itself is skipped.
- In report mode, return the same result row the real run would, with a `WOULD ...`
  status (`WOULD CHANGE`, `WOULD DELETE`). With `-Apply`, the status becomes the outcome
  (`CHANGED`, `DELETED`, `ERROR`).
- The first log line states the mode:
  `APPLY` or `REPORT (use -Apply to make changes)`.
- Pass the switch into helpers as `[bool]$Apply`.

Do:
```powershell
if (-not $Apply) {
    Write-Log "[$ServerName] Would change $currentStartup -> $StartupType"
    $row.Status = 'WOULD CHANGE'
    return $row
}
Set-RemoteServiceStartup -ServerName $ServerName -ServiceName $ServiceName -StartupType $StartupType
$row.Status = 'CHANGED'
```
Don't:
```powershell
[CmdletBinding(SupportsShouldProcess)]
param()
if ($PSCmdlet.ShouldProcess($ServerName, 'Change startup type')) { ... }
```

## Naming and casing

| What | Case | Example |
|---|---|---|
| Functions | `Verb-Noun`, approved verb (`Get-Verb`), singular noun | `Get-RemoteServiceStartup` |
| Parameters (script and function) | PascalCase | `$ComputerName`, `$ServiceName` |
| Script-level settings | PascalCase | `$CsvFolder`, `$RegionConfigs` |
| Hashtable keys, object properties | PascalCase | `ServerName = ...`, `Status = ...` |
| Class names (rare) | PascalCase | `class ServerResult` |
| Local and loop variables | camelCase | `$serverName`, `$rows`, `$csvPath` |

- A parameter that takes a list keeps the singular name, as built-in cmdlets do
  (`[string[]]$ComputerName`, like `Invoke-Command -ComputerName`).
- Name local variables in the plural when they hold a collection (`$rows`,
  `$failedRows`) and in the singular when they hold one value (`$row`), because the name
  then tells the reader whether to loop over it.

Do:
```powershell
function Get-UserReport {
    param(
        [string[]]$UserName
    )

    $reportRows = foreach ($userName in $UserName) { ... }
}
```
Don't:
```powershell
function fetchUsers {
    param(
        [string[]]$user_names
    )

    $ReportRows = foreach ($User in $user_names) { ... }
}
```

## Formatting

- Indent with 4 spaces, never tabs.
- Put the opening `{` on the same line as its statement. Start `else`, `elseif`, `catch`
  and `finally` on a new line after the closing `}`, as in the example script.
- Use single quotes for strings unless they contain a variable or expression to expand,
  because a single-quoted string can't change unexpectedly.
- Line up the `=` signs in related lines: back-to-back assignments (such as the
  `CONFIGURATION` settings), splat hashtables and `[PSCustomObject]@{}` blocks. Pad
  after the name with spaces so every `=` sits one space past the longest name, because
  aligned values are faster to scan and compare.

  Do:
  ```powershell
  $childItemParams = @{
      Path        = $folderPath
      Recurse     = $true
      ErrorAction = 'Stop'
  }
  ```
  Don't:
  ```powershell
  $childItemParams = @{
      Path = $folderPath
      Recurse = $true
      ErrorAction = 'Stop'
  }
  ```
- Keep a pipeline on one line. Only when the whole line would pass 100 characters, break
  it after each `|` and indent the following commands one level.

## Readability

- No aliases in scripts (`Where-Object`, not `?`; `ForEach-Object`, not `%`), because
  aliases differ across platforms and hurt readability.
- Use full parameter names, not positional arguments, for anything beyond the first
  obvious one.
- Use splatting when a call has more than three parameters.

## Keep it Simple, Stupid

The people reading and maintaining these scripts are junior engineers. Prefer simple,
easy-to-read code over "elegant" or clever code.

- Write the obvious version first. Reach for something more advanced (classes,
  runspaces, `ForEach-Object -Parallel`, .NET calls) only when the simple version is
  too slow or can't do the job, and say why in a short comment.
- Use a `foreach` statement instead of `ForEach-Object` when the body is more than one
  line, because it reads like a normal loop and is easier to debug.
- Store intermediate results in well-named variables instead of nesting calls or
  chaining long expressions, because a name explains the step and gives a place to
  inspect it.
- Prefer a plain `if` / `elseif` / `else` over clever tricks such as array indexing on a
  boolean or long `-and` / `-or` chains on one line.
- Some repetition is fine. Two short, similar functions (like `Get-RemoteServiceStartup`
  and `Set-RemoteServiceStartup` in the example) are easier to follow than one function
  full of switches. Only merge them when there are three or more copies or they're long.
- Never use `Invoke-Expression` or build code as strings, because it's hard to read and
  unsafe with any outside input.

## Logging with `Write-Log`

Every script that reports progress to the console includes this `Write-Log` function,
pasted as-is into `FUNCTIONS`, and uses it for all status messages: progress, results,
warnings and errors. One timestamped, color-coded format makes long runs easy to scan.

```powershell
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
```

- Prefix per-target messages with the target in brackets: `"[$ServerName] Changed ..."`.
- `Success` for a completed change or a saved file, `Warning` for something that needs a
  look but didn't fail, `Error` for a failure.
- Use `Write-Verbose` only for extra detail that is noise on a normal run.
- Don't use `Write-Output` for status messages, because it mixes them into the function's
  returned objects.

## Output

- Helper functions return objects, not formatted text. Never use `Format-*` inside a
  helper.
- For work across many targets, return one `[PSCustomObject]` row per target with the
  same properties every time, including a `Status` and a `Detail` column. A failure
  becomes an `ERROR` row with the message in `Detail`; never drop a failed target
  silently.
- Only the `Invoke-*` entry point shows a summary on screen, with
  `Format-Table ... | Out-Host`, then saves the rows to a timestamped CSV
  (`<Prefix>-yyyyMMdd-HHmmss.csv`) and logs its path. End with a `Warning` log line
  counting the failed rows, if there are any.

## Common mistakes

Defaults to resist. Each one breaks a rule above:

- Adding `SupportsShouldProcess` / `-WhatIf` instead of a report-by-default `-Apply` switch.
- Adding a `Read-Host` confirmation before applying changes.
- Putting `[Parameter(Mandatory)]` or `[ValidateNotNullOrEmpty()]` on every parameter.
- Naming local variables in PascalCase (`$ServerName` inside a loop) or parameters in
  camelCase.
- Calling `Format-Table` inside a helper, or returning formatted strings instead of
  objects.
- Using `Write-Output` or bare strings for status messages instead of `Write-Log`.
- Writing a different logging helper instead of pasting the standard `Write-Log`.
- Adding comment-based help the user didn't ask for.
- Leaving top-level code outside the `Invoke-*` entry point.

## Checking your work

- If `Invoke-ScriptAnalyzer` (the PSScriptAnalyzer module) is installed, run it on the
  script you wrote or changed and fix what it reports. Where it disagrees with a rule in
  this file, this file wins. These findings are expected and must not be "fixed":
  - `PSAvoidUsingWriteHost` and `PSAvoidOverwritingBuiltInCmdlets` on `Write-Log`.
  - `PSUseShouldProcessForStateChangingFunctions`: changes are gated by `-Apply`.
  - `PSReviewUnusedParameter` on script parameters that `Invoke-*` reads directly.

  If it isn't installed, skip this step and don't install it without asking.
