# CommanDOS: menus of PowerShell one-liners, read from .conf files.
#   commandos [FILE.conf | DIR]   open the menus (default: the bundled ones and your own)
#   commandos --shortcut          put a CommanDOS shortcut on the desktop
#   commandos --help | --version
# Force UTF-8 output and wide-char support
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# ─── Config ────────────────────────────────────────────────────────
$version = "1.4.0"
$menuTitle = "- [CommanDOS] [v$version]"
$selectedIndex = 0
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { $PWD.Path }
# Bundled menus live next to this script, wherever it is installed. Your own
# go into %APPDATA%\CommanDOS\menu: updates replace the bundled ones only.
$defaultDirs = @((Join-Path $scriptDir "menu"), (Join-Path $env:APPDATA "CommanDOS\menu"))
$confPathArg = $args[0]
$logoFile = Join-Path $scriptDir "logo.txt"

switch -Regex ($confPathArg) {
    '^(-h|--help|/\?)$' {
        Write-Host "Usage: commandos [FILE.conf | DIR] [--shortcut] [--help] [--version]"
        Write-Host ""
        Write-Host "Opens a menu of the .conf files in:"
        foreach ($d in $defaultDirs) { Write-Host "  $d" }
        Write-Host "A .conf line is 'Label : PowerShell command'. Arrows move, Enter runs, Esc goes back."
        exit 0
    }
    '^(-v|--version)$' { Write-Host "CommanDOS $version"; exit 0 }
    '^--shortcut$' {
        $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) "CommanDOS.lnk"
        $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
        $shortcut.TargetPath = "powershell.exe"
        $shortcut.Arguments = "-NoLogo -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        $shortcut.WorkingDirectory = $env:USERPROFILE
        $shortcut.IconLocation = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
        $shortcut.Save()
        Write-Host "Shortcut: $lnk"
        exit 0
    }
    '^-' { Write-Host "commandos: unknown option $confPathArg (try --help)" -ForegroundColor Red; exit 2 }
}

# ─── Load Logo (if exists) ─────────────────────────────────────────
function Show-Logo {
    if (Test-Path $logoFile) {
        $logo = Get-Content $logoFile -Encoding UTF8
        foreach ($line in $logo) {
            # Optional: center the line, accounting for wide chars
            $rawLen = ($line | Measure-Object -Character).Characters
            $pad = [Math]::Max(0, ([Console]::WindowWidth - $rawLen) / 2)
            Write-Output (" " * $pad + $line)
        }
        Write-Host ""
    }
}

# ─── Resolve Conf Source ───────────────────────────────────────────
function Resolve-ConfDirectory {
    if ($confPathArg) {
        if (Test-Path $confPathArg -PathType Leaf) {
            return @{ Mode = "file"; Value = @((Resolve-Path $confPathArg).Path) }
        }
        elseif (Test-Path $confPathArg -PathType Container) {
            return @{ Mode = "dir"; Value = @((Resolve-Path $confPathArg).Path) }
        }
        Write-Host "No such file or folder: $confPathArg" -ForegroundColor Red
    }
    else {
        $dirs = @($defaultDirs | Where-Object { (Test-Path $_ -PathType Container) -and (Get-ChildItem $_ -Filter *.conf) })
        if ($dirs.Count) { return @{ Mode = "dir"; Value = $dirs } }
        if (Get-ChildItem . -Filter *.conf) {
            return @{ Mode = "dir"; Value = @((Resolve-Path .).Path) }
        }
    }

    # Ask only someone who can answer: with input from a pipe or file, Read-Host
    # returns at once and the question would repeat forever.
    if ([Console]::IsInputRedirected) {
        Write-Host "No .conf files found. Run: commandos FILE.conf or commandos DIR" -ForegroundColor Red
        exit 2
    }
    for ($try = 1; $try -le 3; $try++) {
        $answer = Read-Host "Enter path to a .conf file or folder with .conf files"
        if ($null -eq $answer) { break }
        if ($answer -and (Test-Path $answer -PathType Leaf)) {
            return @{ Mode = "file"; Value = @((Resolve-Path $answer).Path) }
        }
        elseif ($answer -and (Test-Path $answer -PathType Container)) {
            return @{ Mode = "dir"; Value = @((Resolve-Path $answer).Path) }
        }
        Write-Host "Invalid path. Try again." -ForegroundColor Red
    }
    Write-Host "No menu to show." -ForegroundColor Red
    exit 2
}

$confSource = Resolve-ConfDirectory

# ─── Generate Menu from .conf Files ────────────────────────────────
function Get-ConfMenu {
    $menuOptions = @()

    if ($confSource.Mode -eq "file") {
        $menuOptions += @{
            Label = [System.IO.Path]::GetFileNameWithoutExtension($confSource.Value[0]) -replace '[_\-]', ' '
            Path = $confSource.Value[0]
        }
    } else {
        $files = foreach ($dir in $confSource.Value) { Get-ChildItem -Path $dir -Filter *.conf }
        foreach ($file in $files) {
            $menuOptions += @{
                Label = $file.BaseName -replace '[_\-]', ' '
                Path = $file.FullName
            }
        }
    }

    $menuOptions += @{ Label = "Exit"; Path = "exit" }
    return $menuOptions
}

# ─── Draw Menu ─────────────────────────────────────────────────────
function Draw-Menu {
    Clear-Host
    Show-Logo
    Write-Host "`n$menuTitle`n" -ForegroundColor Cyan
    for ($i = 0; $i -lt $menuOptions.Count; $i++) {
        if ($i -eq $selectedIndex) {
            Write-Host " > " -NoNewline -ForegroundColor Green
            Write-Host $menuOptions[$i].Label -ForegroundColor Green
        } else {
            Write-Host "   " -NoNewline
            Write-Host $menuOptions[$i].Label
        }
    }
}

# ─── Run Submenu from Selected .conf File ──────────────────────────
function Run-SubMenuFromConf($confPath) {
    $menuOptions = @()
    $lines = Get-Content $confPath -Encoding UTF8 | Where-Object { $_ -match "\s*:\s*" -and $_ -notmatch '^\s*#' }
    
    foreach ($line in $lines) {
        $parts = $line -split "\s*:\s*", 2
        $label = $parts[0].Trim()
        $command = $parts[1].Trim()
        if ($command -eq "__INSTALL__") {
            $command = {
                if (Get-Command szmelc -ErrorAction SilentlyContinue) {
                    # Installed by Szmelc Core: it updates CommanDOS in place.
                    szmelc update commandos
                    Write-Host "Restart CommanDOS to use the new version." -ForegroundColor Cyan
                    return
                }
                Write-Host "`nDownloading CommanDOS...`n" -ForegroundColor Yellow
                $repoUrl = "https://github.com/Szmelc-INC/CommanDOS/"
                $repoZip = "https://github.com/Szmelc-INC/CommanDOS/archive/refs/heads/main.zip"
                $downloadPath = "$env:TEMP\CommanDOS.zip"
                $extractPath = "$env:USERPROFILE\CommanDOS"

                if (Get-Command git -ErrorAction SilentlyContinue) {
                    git clone $repoUrl $extractPath
                }
                elseif (Get-Command wget -ErrorAction SilentlyContinue) {
                    wget $repoZip -OutFile $downloadPath
                    Expand-Archive -Path $downloadPath -DestinationPath $extractPath -Force
                }
                else {
                    Invoke-WebRequest -Uri $repoZip -OutFile $downloadPath
                    Expand-Archive -Path $downloadPath -DestinationPath $extractPath -Force
                }

                Write-Host "`nCommanDOS downloaded to $extractPath!`n" -ForegroundColor Green
                Write-Host "Press any key to return to menu..." -ForegroundColor Cyan
                [Console]::ReadKey($true) | Out-Null
            }
        }
        $menuOptions += @{ Label = $label; Command = $command }
    }

    $subSelectedIndex = 0
    while ($true) {
        Clear-Host
        Write-Host "`n$confPath`n" -ForegroundColor Magenta
        for ($i = 0; $i -lt $menuOptions.Count; $i++) {
            if ($i -eq $subSelectedIndex) {
                Write-Host " > " -NoNewline -ForegroundColor Yellow
                Write-Host $menuOptions[$i].Label -ForegroundColor Yellow
            } else {
                Write-Host "   " -NoNewline
                Write-Host $menuOptions[$i].Label
            }
        }

        $key = [Console]::ReadKey($true).Key
        switch ($key) {
            'UpArrow'   { if ($subSelectedIndex -gt 0) { $subSelectedIndex-- } }
            'DownArrow' { if ($subSelectedIndex -lt $menuOptions.Count - 1) { $subSelectedIndex++ } }
            'Enter' {
                $command = $menuOptions[$subSelectedIndex].Command
                if ($command -eq "exit") { return }
                if ($command -is [scriptblock]) {
                    & $command
                } else {
                    Clear-Host
                    Write-Host "`nExecuting: $($menuOptions[$subSelectedIndex].Label)...`n" -ForegroundColor Cyan
                    Invoke-Expression $command
                }
                Write-Host "`nPress any key to return to submenu..." -ForegroundColor Gray
                [Console]::ReadKey($true) | Out-Null
            }
            'Escape' { return }
        }
    }
}

# ─── Main Menu Loop ────────────────────────────────────────────────
$menuOptions = Get-ConfMenu
[Console]::CursorVisible = $false

try {
    :main while ($true) {
        Draw-Menu
        $key = [Console]::ReadKey($true).Key
        switch ($key) {
            'UpArrow'   { if ($selectedIndex -gt 0) { $selectedIndex-- } }
            'DownArrow' { if ($selectedIndex -lt $menuOptions.Count - 1) { $selectedIndex++ } }
            'Enter' {
                $choice = $menuOptions[$selectedIndex]
                if ($choice.Path -eq "exit") { break main } # a bare break would only leave the switch
                Run-SubMenuFromConf $choice.Path
                $menuOptions = Get-ConfMenu  # refresh
            }
            'Escape' { break main }
        }
    }
}
finally {
    [Console]::CursorVisible = $true
    Clear-Host
}
