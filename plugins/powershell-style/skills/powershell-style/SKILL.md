---
name: powershell-style
description: "The user's PowerShell script style guide: how their .ps1 scripts should be laid out, read and behave. Use whenever writing, editing, refactoring or reviewing a PowerShell script (.ps1), including one-off scripts and snippets in chat, even if the user doesn't mention style. Not for modules (.psm1, .psd1)."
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
-->

## Structure

- Start every script with `[CmdletBinding()]` and a `param()` block, because it gives the
  script `-Verbose`, and that flows down to every function it calls.
- Don't write comment-based help (`.SYNOPSIS`, `.DESCRIPTION`, `.EXAMPLE`) unless the user
  asks for it or says the script will be shared as a reusable tool.
- After `param()`, split the script into three sections, in this order, each opened by a
  banner header, because a reader can jump straight to settings, helpers or the entry point:
  1. `CONFIGURATION`: the `$script:` settings.
  2. `FUNCTIONS`: the helper functions, one per step.
  3. `MAIN EXECUTION`: the entry-point `Invoke-*` function and the single call to it.

  Each banner is 79 characters wide, with the title centered in capitals and a blank line
  after it:
  ```powershell
  #=============================================================================#
  #                               CONFIGURATION                                 #
  #=============================================================================#
  ```
- Script-wide settings go in `CONFIGURATION` as `$script:` variables in PascalCase.
  Functions read them with the `$script:` prefix, because that makes it obvious where a
  value comes from and gives one place to change it.
- Treat `$script:` settings as read-only. Functions never assign to them, because a
  setting that any function can change hides where a value really came from.
- All script logic lives inside functions. The only top-level code is the single call to
  the `Invoke-*` entry point at the very bottom, which starts the script.

## Functions

- Stack parameters in a `param()` block one per line, with no blank lines between them.
- Give functions a plain `param()` block. Add `[CmdletBinding()]` only when the function
  needs it (see dry runs below), because `-Verbose` already reaches plain functions from
  the script.
- Pass values in as parameters. Helpers never read the script's own `param()` values
  directly (only the entry-point call at the bottom does), because then each function
  shows everything it depends on.
- Don't add `[Parameter(Mandatory)]` or `[Validate*()]` attributes unless the user asks,
  because they add noise for little gain in internal scripts.

## Dry runs (`-WhatIf`)

Add `-WhatIf` support only when the user asks for a dry run, or when the script makes
bulk changes (for example hundreds of servers or hundreds of files). Targeted, surgical
scripts that change one or a few things don't need it, because it adds code and
indentation for no real safety gain.

When a script does need it:
- The script starts with `[CmdletBinding(SupportsShouldProcess)]`.
- Each function that makes a change (writes, deletes, moves, restarts) also uses
  `[CmdletBinding(SupportsShouldProcess)]` and wraps that change, and only that change, in
  `$PSCmdlet.ShouldProcess()`. Read-only steps run as normal, so a dry run still shows
  real results.

```powershell
function Restart-AppServer {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [string[]]$ServerNames
    )

    foreach ($ServerName in $ServerNames) {
        if ($PSCmdlet.ShouldProcess($ServerName, 'Restart app service')) {
            Restart-Service -Name 'AppService' -ComputerName $ServerName
        }
    }
}
```

## Naming

- Functions use approved `Verb-Noun` names (`Get-Verb` lists them) with a singular noun.
- Parameters and variables are PascalCase.
- Name a parameter or variable in the plural when it holds a collection (`$Files`,
  `$ServerNames`) and in the singular when it holds one value (`$File`, `$ServerName`),
  because the name then tells the reader whether to loop over it.

Do:
```powershell
function Get-UserReport { param([string[]]$UserNames) }
```
Don't:
```powershell
function fetchUsers { param([string[]]$user_name) }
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
  $ChildItemParams = @{
      Path        = $FolderPath
      Recurse     = $true
      ErrorAction = 'Stop'
  }
  ```
  Don't:
  ```powershell
  $ChildItemParams = @{
      Path = $FolderPath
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
- Some repetition is fine. Two short, similar functions (like `Get-LargestFile` and
  `Get-SmallestFile` in the example) are easier to follow than one function full of
  switches. Only merge them when there are three or more copies or they're long.
- Never use `Invoke-Expression` or build code as strings, because it's hard to read and
  unsafe with any outside input.

## Output

- Return objects, not formatted text. Never use `Format-*` inside functions.
- Use `Write-Verbose` for progress and `Write-Warning` for problems. Avoid `Write-Host`
  except in interactive-only scripts.

## Checking your work

- If `Invoke-ScriptAnalyzer` (the PSScriptAnalyzer module) is installed, run it on the
  script you wrote or changed and fix what it reports. Where it disagrees with a rule in
  this file (for example `Write-Host` in an interactive script), this file wins. If it
  isn't installed, skip this step and don't install it without asking.
