# InvictusOS Xiphos Educational Software
 
Two simple scripts to install and remove educational apps on InvictusOS Xiphos.
 
- `install.sh` - pick the apps you want from a big list
- `uninstall.sh` - remove everything `install.sh` installed
 
## Requirements
 
- InvictusOS Xiphos (Debian-based, uses `apt`)
- Root access (`sudo`)
- Internet connection
- `whiptail` for the checklist menu (usually pre-installed; a text menu is used if it is missing)
 
## Install
 
Make the scripts executable once:
 
```bash
chmod +x install.sh uninstall.sh
```
 
Then run:
 
```bash
sudo ./install.sh
```
 
A checklist opens with about 85 apps. Use:
 
- **Arrow keys** to move
- **Space** to select an app
- **Enter** to start installing
 
### Options
 
| Command | What it does |
|---|---|
| `sudo ./install.sh` | Interactive menu |
| `sudo ./install.sh --all` | Install every available app |
| `./install.sh --list` | Print the app list (no root needed) |
 
Apps that are not in your repositories are skipped automatically.
 
## Uninstall
 
```bash
sudo ./uninstall.sh
```
 
It shows what will be removed and asks for confirmation. To skip the question:
 
```bash
sudo ./uninstall.sh -y
```
 
Only packages that `install.sh` installed are removed. Apps you already had on your system are left alone.
 
## App categories
 
- Kids and early learning (GCompris, Tux Paint, Tux Math, ...)
- Math (KBruch, KmPlot, Maxima, Octave, R, ...)
- Science (Kalzium, Stellarium, Avogadro, Step, ...)
- Geography and history (KGeography, Marble, ...)
- Languages and reading (KLettres, Parley, Anki, Calibre, ...)
- Typing (KTouch, GNU Typist)
- Programming (KTurtle, Thonny, Geany, Jupyter, ...)
- Office and notes (LibreOffice, Xournal++, Freeplane, ...)
- Creative and media (GIMP, Inkscape, Krita, Audacity, Blender, ...)
- Chess and logic (GNU Chess, PyChess, Sudoku, ...)
- Misc tools (Kiwix, OBS Studio, ...)
 
Run `./install.sh --list` for the full list.
 
## Where it keeps track
 
`install.sh` saves the list of newly installed packages in:
 
```
/var/lib/invictusos-xiphos/installed.list
```
 
`uninstall.sh` reads this file and deletes it when finished.
 
## Adding your own apps
 
Open `install.sh` and add a line to the `APPS` list:
 
```bash
"package-name|Short description"
```
 
The package name must exist in `apt`.
 
## License
 
Part of the InvictusOS project.
 
