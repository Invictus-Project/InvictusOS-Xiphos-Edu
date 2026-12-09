#!/usr/bin/env bash
# InvictusOS Xiphos Educational Software - installer
# Lets you pick educational apps from a big list and installs them with apt.
# Usage: sudo ./install.sh          (interactive menu)
#        sudo ./install.sh --all    (install everything)
#        ./install.sh --list        (just list the apps)

set -euo pipefail

STATE_DIR="/var/lib/invictusos-xiphos"
STATE_FILE="$STATE_DIR/installed.list"

# Format: package|Description
APPS=(
  # --- Kids & early learning ---
  "gcompris-qt|GCompris - 100+ activities for kids 2-10"
  "tuxpaint|Tux Paint - drawing for young children"
  "tuxpaint-stamps-default|Tux Paint stamps"
  "tuxmath|Tux Math - arcade math game"
  "tuxtype|Tux Typing - typing game"
  "childsplay|Childsplay - games for young kids"
  "ktuberling|KTuberling - potato-head style game"
  "kid3|Kid3 - audio tag editor"
  # --- Math ---
  "kbruch|KBruch - fractions practice"
  "kmplot|KmPlot - function plotter"
  "geogebra|GeoGebra - geometry and algebra (if available)"
  "kig|Kig - interactive geometry"
  "maxima|Maxima - computer algebra system"
  "wxmaxima|wxMaxima - Maxima GUI"
  "gnuplot|Gnuplot - graph plotting"
  "octave|GNU Octave - numerical computing"
  "scilab|Scilab - scientific computing"
  "r-base|R - statistics language"
  "cantor|Cantor - math frontend for Maxima/Octave/Python"
  # --- Science ---
  "kalzium|Kalzium - periodic table"
  "gperiodic|gPeriodic - periodic table"
  "avogadro|Avogadro - molecule editor"
  "step|Step - physics simulator"
  "stellarium|Stellarium - planetarium"
  "kstars|KStars - desktop planetarium"
  "celestia-gnome|Celestia - space simulator"
  "marble|Marble - virtual globe and atlas"
  "qelectrotech|QElectroTech - electrical diagrams"
  "kicad|KiCad - electronics design"
  "ngspice|ngspice - circuit simulator"
  # --- Geography & history ---
  "kgeography|KGeography - geography trainer"
  "gnome-maps|GNOME Maps"
  # --- Languages & reading ---
  "klettres|KLettres - learn letters and sounds"
  "kanagram|Kanagram - anagram game"
  "khangman|KHangMan - hangman word game"
  "kwordquiz|KWordQuiz - flashcards"
  "parley|Parley - vocabulary trainer"
  "anki|Anki - spaced-repetition flashcards"
  "goldendict|GoldenDict - dictionary lookup"
  "fbreader|FBReader - e-book reader"
  "calibre|Calibre - e-book manager"
  "okular|Okular - document viewer"
  "zeal|Zeal - offline documentation browser"
  # --- Typing ---
  "ktouch|KTouch - touch typing tutor"
  "gtypist|GNU Typist - terminal typing tutor"
  # --- Programming ---
  "kturtle|KTurtle - Logo programming for kids"
  "thonny|Thonny - beginner Python IDE"
  "idle|IDLE - Python editor"
  "geany|Geany - lightweight code editor"
  "python3-numpy|NumPy"
  "python3-matplotlib|Matplotlib"
  "jupyter-notebook|Jupyter Notebook"
  "default-jdk|Java JDK"
  "build-essential|GCC / make toolchain"
  "sqlitebrowser|DB Browser for SQLite"
  # --- Office & notes ---
  "libreoffice|LibreOffice suite"
  "libreoffice-help-en-us|LibreOffice help (English)"
  "xournalpp|Xournal++ - handwritten notes"
  "freeplane|Freeplane - mind maps"
  "vym|VYM - mind mapping"
  "cherrytree|CherryTree - hierarchical notes"
  "zim|Zim - desktop wiki"
  "scribus|Scribus - desktop publishing"
  # --- Creative & media ---
  "gimp|GIMP - image editor"
  "inkscape|Inkscape - vector graphics"
  "krita|Krita - digital painting"
  "audacity|Audacity - audio editor"
  "kdenlive|Kdenlive - video editor"
  "openshot-qt|OpenShot - video editor"
  "musescore3|MuseScore - music notation"
  "lmms|LMMS - music production"
  "blender|Blender - 3D modelling"
  "tuxguitar|TuxGuitar - tablature editor"
  # --- Chess & logic ---
  "gnuchess|GNU Chess"
  "pychess|PyChess"
  "gnome-sudoku|Sudoku"
  "kapman|Kapman - Pac-Man style game"
  "ksudoku|KSudoku"
  # --- Misc learning tools ---
  "kiwix|Kiwix - offline Wikipedia reader"
  "recoll|Recoll - desktop search"
  "simplescreenrecorder|SimpleScreenRecorder"
  "obs-studio|OBS Studio - recording/streaming"
)

list_apps() {
  for entry in "${APPS[@]}"; do
    printf '%-26s %s\n' "${entry%%|*}" "${entry#*|}"
  done
}

if [[ "${1:-}" == "--list" ]]; then
  list_apps
  exit 0
fi

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo $0" >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This installer needs apt (Debian-based InvictusOS)." >&2
  exit 1
fi

echo "==> Updating package lists..."
apt-get update -qq

# Keep only packages that exist in the enabled repositories
AVAILABLE=()
for entry in "${APPS[@]}"; do
  pkg="${entry%%|*}"
  if apt-cache show "$pkg" >/dev/null 2>&1; then
    AVAILABLE+=("$entry")
  fi
done

if [[ ${#AVAILABLE[@]} -eq 0 ]]; then
  echo "No educational packages found in your repositories." >&2
  exit 1
fi

SELECTED=()

if [[ "${1:-}" == "--all" ]]; then
  for entry in "${AVAILABLE[@]}"; do SELECTED+=("${entry%%|*}"); done
elif command -v whiptail >/dev/null 2>&1; then
  MENU=()
  for entry in "${AVAILABLE[@]}"; do
    MENU+=("${entry%%|*}" "${entry#*|}" "OFF")
  done
  CHOICE=$(whiptail --title "InvictusOS Xiphos Educational Software" \
    --checklist "SPACE = select, ENTER = install, TAB = buttons" \
    24 78 15 "${MENU[@]}" 3>&1 1>&2 2>&3 --separate-output) || {
      echo "Cancelled."; exit 0; }
  while IFS= read -r line; do
    [[ -n "$line" ]] && SELECTED+=("$line")
  done <<< "$CHOICE"
else
  echo "Available apps:"
  i=1
  for entry in "${AVAILABLE[@]}"; do
    printf '%3d) %-26s %s\n' "$i" "${entry%%|*}" "${entry#*|}"
    i=$((i + 1))
  done
  read -rp "Enter numbers (space separated), or 'all': " ANSWER
  if [[ "$ANSWER" == "all" ]]; then
    for entry in "${AVAILABLE[@]}"; do SELECTED+=("${entry%%|*}"); done
  else
    for n in $ANSWER; do
      if [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#AVAILABLE[@]} )); then
        entry="${AVAILABLE[$((n - 1))]}"
        SELECTED+=("${entry%%|*}")
      fi
    done
  fi
fi

if [[ ${#SELECTED[@]} -eq 0 ]]; then
  echo "Nothing selected."
  exit 0
fi

# Remember only packages we are about to newly install,
# so uninstall.sh never removes something you already had.
mkdir -p "$STATE_DIR"
touch "$STATE_FILE"
NEW=()
for pkg in "${SELECTED[@]}"; do
  if ! dpkg -s "$pkg" >/dev/null 2>&1; then
    NEW+=("$pkg")
  fi
done

echo "==> Installing: ${SELECTED[*]}"
DEBIAN_FRONTEND=noninteractive apt-get install -y "${SELECTED[@]}"

if [[ ${#NEW[@]} -gt 0 ]]; then
  printf '%s\n' "${NEW[@]}" >> "$STATE_FILE"
  sort -u "$STATE_FILE" -o "$STATE_FILE"
fi

echo "==> Done. Run uninstall.sh to remove everything installed by this script."
