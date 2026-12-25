# CommanDOS [v1.4]
> ***A Power User Toolkit 4 Powershell by Szmelc*** \
> ***- CommanDOS*** is an interactive CLI/TUI tool for Windows users, created in PowerShell by Szmelc.INC. \
It allows you to create your own operating menus based on .conf files, which allow you to launch various programs, commands or administrative tools with a single click. \
> Szmelc Commander 2.0 for Windows (XP,7,10,11) [x86_64] \
![coverage](https://img.shields.io/badge/[Core]-49%25-green)

---

```
                                                           __             
  ,- _~.                                     -_____      ,-||-,     -_-/  
 (' /|                             _           ' | -,   ('|||  )   (_ /   
((  ||    /'\\ \\/\\/\\ \\/\\/\\  < \, \\/\\  /| |  |` (( |||--)) (_ --_  
((  ||   || || || || || || || ||  /-|| || ||  || |==|| (( |||--))   --_ ) 
 ( / |   || || || || || || || || (( || || || ~|| |  |,  ( / |  )   _/  )) 
  -____- \\,/  \\ \\ \\ \\ \\ \\  \/\\ \\ \\  ~-____,    -____-   (_-_-
                                             (
```

---

# Setup
## Installation / Update:
Copy & paste into PowerShell (no Administrator needed):
```ps1
irm https://raw.githubusercontent.com/Szmelc-INC/CommanDOS/main/install.ps1 | iex
```
This installs it with [Szmelc Core](https://github.com/Szmelc-INC/szmelc-core) (`szmelc install commandos`; it brings Git through winget if it is missing). Run it again, or `szmelc update commandos`, to update. Then `commandos` works in every new window; `commandos --shortcut` adds a desktop shortcut. Portable: clone the repository and run `.\main.ps1`.

---

# Usage
- `commandos` (or `main.ps1`) lists the `.conf` files from its own `menu\` folder and from `%APPDATA%\CommanDOS\menu` (your own menus, kept across updates), then opens the menu of the one you pick.
- `commandos FILE.conf` or `commandos DIR` opens other menus; `commandos --help`, `--version`, `--shortcut`.

### [.conf]
`.conf` structure
```conf
Entry Name : command to execute
Entry 2 : command2
```
Example `.conf`
```conf
Open Command Prompt : start cmd
Open PowerShell : start powershell
System Information : systeminfo | more
Task Manager : Start-Process taskmgr
Device Manager : Start-Process devmgmt.msc
Network Connections : Start-Process ncpa.cpl
Control Panel : Start-Process control
```

# Screenshots
`Setup` - `install.ps1` \
![image](https://github.com/user-attachments/assets/c0268137-93b0-4a11-be30-89e302873dad)

`Main` - `main.ps1` + `Networking.conf / Admin.conf` \
![image](https://github.com/user-attachments/assets/e6cd9d88-adce-4fd8-8d4f-f8f18999bcdf) ![image](https://github.com/user-attachments/assets/791ac33e-5668-4a96-9594-66bc411d48ab)

`Misc` \
![image](https://github.com/user-attachments/assets/94c769f3-70ad-4126-837d-eae712fc8cbc)
