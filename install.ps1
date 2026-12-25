# CommanDOS installer: installs CommanDOS for this user with Szmelc Core, no
# administrator needed. Run it again to update.
#   irm https://raw.githubusercontent.com/Szmelc-INC/CommanDOS/main/install.ps1 | iex
# Afterwards "commandos" works in every new window; "commandos --shortcut" adds
# a desktop shortcut. Without Core: clone the repository and run .\main.ps1.
& {
  $ErrorActionPreference = 'Stop'
  if (-not (Get-Command szmelc -ErrorAction SilentlyContinue)) {
    Invoke-RestMethod https://szmelc-inc.github.io/szmelc-core/get.ps1 | Invoke-Expression
  }
  if (Get-Command commandos -ErrorAction SilentlyContinue) { szmelc update commandos } else { szmelc install commandos }
}
