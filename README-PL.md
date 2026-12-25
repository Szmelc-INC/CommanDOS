# CommanDOS [v1.4]
> ***A Power User Toolkit 4 Powershell autorstwa Szmelc*** \
> ***- CommanDOS*** to interaktywne narzędzie CLI/TUI dla użytkowników Windows, stworzone w PowerShell przez Szmelc.INC. \
Umożliwia ono tworzenie własnych menu operacyjnych na podstawie plików .conf, które umożliwiają uruchamianie różnych programów, poleceń lub narzędzi administracyjnych jednym kliknięciem. \
> Szmelc Commander 2.0 dla Windows (XP,7,10,11) [x86_64] \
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

# Konfiguracja
## Instalacja/Aktualizacja:
Skopiuj i wklej do PowerShell (bez uprawnień administratora):

```ps1
irm https://raw.githubusercontent.com/Szmelc-INC/CommanDOS/main/install.ps1 | iex
```
Instaluje przez [Szmelc Core](https://github.com/Szmelc-INC/szmelc-core) (`szmelc install commandos`; brakującego Gita doinstaluje przez winget). Aktualizacja: uruchom to ponownie albo `szmelc update commandos`. Potem `commandos` działa w każdym nowym oknie; `commandos --shortcut` dodaje skrót na pulpicie. Wersja przenośna: sklonuj repozytorium i uruchom `.\main.ps1`.

---

# Użycie
- `commandos` (lub `main.ps1`) wyświetla pliki `.conf` z własnego folderu `menu\` oraz z `%APPDATA%\CommanDOS\menu` (Twoje menu, zachowane przy aktualizacjach), a potem otwiera menu wybranego.
- `commandos PLIK.conf` lub `commandos KATALOG` otwiera inne menu; `commandos --help`, `--version`, `--shortcut`.

### [.conf]
`.conf` struktura
```conf
Nazwa wpisu: polecenie do wykonania
Wpis 2: command2
```
Przykład `.conf`
```conf
Otwórz wiersz poleceń: start cmd
Otwórz PowerShell: start powershell
Informacje o systemie: systeminfo | more
Menedżer zadań: Start-Process taskmgr
Menedżer urządzeń: Start-Process devmgmt.msc
Połączenia sieciowe: Start-Process ncpa.cpl
Panel sterowania: Start-Process control
```

# Zrzuty ekranu
`Setup` - `install.ps1` \
![image](https://github.com/user-attachments/assets/c0268137-93b0-4a11-be30-89e302873dad)

`Main` - `main.ps1` + `Networking.conf / Admin.conf` \
![obraz](https://github.com/user-attachments/assets/e6cd9d88-adce-4fd8-8d4f-f8f18999bcdf) ![obraz](https://github.com/user-attachments/assets/791ac33e-5668-4a96-9594-66bc411d48ab)

`Różne` \
![obraz](https://github.com/user-attachments/assets/94c769f3-70ad-4126-837d-eae712fc8cbc)
