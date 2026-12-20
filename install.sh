#!/usr/bin/env bash
#
# dotfiles installer for lithium91
#
# For each selected component this installs Fedora packages (dnf), third-party
# plugins and fonts by their upstream methods (git / curl), and symlinks to the
# configs stored in this repository. Safe to re-run: whatever is already in
# place is skipped.
#
#   ./install.sh                 interactive component picker
#   ./install.sh --zsh --tmux    only the listed components
#   ./install.sh --all           everything, no questions
#   ./install.sh --list          what each component pulls in
#   ./install.sh --help
#
set -euo pipefail

readonly OWNER="lithium91"
readonly VERSION="1.0"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

OMZ="$HOME/.oh-my-zsh"
CUSTOM="$OMZ/custom"
FONT="IosevkaTerm Nerd Font Mono"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IosevkaTerm.zip"

# --- Output -------------------------------------------------------------------
# Colours only on a terminal that understands them, and never with NO_COLOR.
# A Linux text console also gets plain markers instead of glyphs.
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-}" != linux ]; then
    C_RESET=$'\e[0m' C_BOLD=$'\e[1m' C_DIM=$'\e[2m'
    C_RED=$'\e[31m' C_GREEN=$'\e[32m' C_YELLOW=$'\e[33m' C_BLUE=$'\e[34m' C_CYAN=$'\e[36m'
    ART_COLORS=($'\e[38;5;51m' $'\e[38;5;45m' $'\e[38;5;39m' $'\e[38;5;33m' $'\e[38;5;27m' $'\e[38;5;62m')
    S_STEP='❱' S_OK='✔' S_PICK='❱'
else
    C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE='' C_CYAN=''
    ART_COLORS=()
    S_STEP='>' S_OK='+' S_PICK='>'
fi

info()   { printf '%s\n' "${C_BOLD}${C_BLUE}${S_STEP}${C_RESET} ${C_BOLD}$*${C_RESET}"; }
detail() { printf '  %s\n' "$*"; }
ok()     { printf '  %s %s\n' "${C_BOLD}${C_GREEN}${S_OK}${C_RESET}" "$*"; }
warn()   { printf '%s\n' "${C_YELLOW}warning:${C_RESET} $*" >&2; }
die()    { printf '%s\n' "${C_RED}error:${C_RESET} $*" >&2; exit 1; }

trap 'die "install failed at line $LINENO"' ERR

banner() {
    local i=0 line color
    while IFS= read -r line; do
        color=''
        [ ${#ART_COLORS[@]} -gt 0 ] && color="${ART_COLORS[$((i % ${#ART_COLORS[@]}))]}"
        printf '%s%s%s\n' "$color" "$line" "$C_RESET"
        i=$((i + 1))
    done <<'ART'
██╗     ██╗████████╗██╗  ██╗██╗██╗   ██╗███╗   ███╗ █████╗  ██╗
██║     ██║╚══██╔══╝██║  ██║██║██║   ██║████╗ ████║██╔══██╗███║
██║     ██║   ██║   ███████║██║██║   ██║██╔████╔██║╚██████║╚██║
██║     ██║   ██║   ██╔══██║██║██║   ██║██║╚██╔╝██║ ╚═══██║ ██║
███████╗██║   ██║   ██║  ██║██║╚██████╔╝██║ ╚═╝ ██║ █████╔╝ ██║
╚══════╝╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝ ╚═════╝ ╚═╝     ╚═╝ ╚════╝  ╚═╝
ART
    printf '%s\n' "${C_DIM}  dotfiles installer v${VERSION}  ·  ${OWNER}${C_RESET}"
}

# --- Components ---------------------------------------------------------------
# The order here is the order of installation.
COMPONENTS=(zsh tmux nvim alacritty gnome)

declare -A SUMMARY=(
    [zsh]="oh-my-zsh · powerlevel10k · zoxide"
    [tmux]="TPM + plugins · status bar tools"
    [nvim]="lazy.nvim · LSP servers · treesitter · fzf, ripgrep"
    [alacritty]="terminal · IosevkaTerm Nerd Font Mono"
    [gnome]="dconf settings · desktop, shell, keybindings · run-or-raise shortcuts"
)

# Fedora packages each component needs. "common" is added for every run.
declare -A PACKAGES=(
    [common]="git curl unzip"                 # fetching plugins; Mason downloads in nvim
    [zsh]="zsh zoxide"                        # zoxide: directory jumps set up in .zshrc
    [tmux]="tmux zsh procps-ng gawk"          # zsh is tmux's default-shell; free, vmstat and awk feed the status bar
    [nvim]="neovim fzf ripgrep gcc gcc-c++ nodejs npm wl-clipboard"   # fzf-lua search, treesitter builds, Mason's npm servers, Wayland clipboard
    [alacritty]="alacritty zsh tmux"          # the config starts zsh inside tmux
    [gnome]="dconf"                           # loads the saved settings
)

# "<path in this repository>:<path relative to \$HOME>"
declare -A LINKS=(
    [zsh]="zsh/.zshrc:.zshrc zsh/.zprofile:.zprofile zsh/.p10k.zsh:.p10k.zsh"
    [tmux]="tmux/.config/tmux:.config/tmux"
    [nvim]="nvim/.config/nvim:.config/nvim"
    [alacritty]="alacritty/.config/alacritty:.config/alacritty"
    [gnome]="gnome/.config/run-or-raise:.config/run-or-raise"   # dconf part is loaded in setup_gnome
)

declare -A SELECTED=()   # component name -> 1

is_selected() { [ "${SELECTED[$1]:-}" = 1 ]; }

select_all() {
    local c
    for c in "${COMPONENTS[@]}"; do SELECTED[$c]=1; done
}

selected_names() {
    local c names=""
    for c in "${COMPONENTS[@]}"; do
        if is_selected "$c"; then names="${names:+$names, }$c"; fi
    done
    printf '%s\n' "$names"
}

usage() {
    local c
    cat <<EOF
Usage: ./install.sh [options]

Options:
EOF
    for c in "${COMPONENTS[@]}"; do
        printf '  --%-10s install %s\n' "$c" "$c"
    done
    printf '  --%-10s %s\n' all "install every component without asking" \
        list "show what each component pulls in" \
        h "show this help (--help works too)"
    cat <<EOF

Without options the script shows an interactive picker when run from a
terminal, and installs everything otherwise.
EOF
}

list_components() {
    local c entry links
    for c in "${COMPONENTS[@]}"; do
        links=""
        for entry in ${LINKS[$c]}; do links="${links:+$links }~/${entry#*:}"; done   # word splitting is intended
        printf '%s\n' "${C_BOLD}$c${C_RESET}  ${C_DIM}${SUMMARY[$c]}${C_RESET}"
        printf '  packages  %s\n' "${PACKAGES[common]} ${PACKAGES[$c]}"
        printf '  links     %s\n\n' "$links"
    done
}

# --- Component picker ---------------------------------------------------------
# Arrow keys move, space toggles, enter confirms, q quits.
draw_picker() {
    local i name mark pointer
    printf '%s\n' "${C_BOLD}Which components should I install?${C_RESET}"
    for i in "${!COMPONENTS[@]}"; do
        name="$(printf '%-10s' "${COMPONENTS[i]}")"
        if [ "${state[$i]}" = 1 ]; then mark="${C_GREEN}[x]${C_RESET}"; else mark="${C_DIM}[ ]${C_RESET}"; fi
        pointer=' '
        if [ "$i" -eq "$cursor" ]; then
            pointer="${C_BOLD}${C_CYAN}${S_PICK}${C_RESET}"
            name="${C_BOLD}${name}${C_RESET}"
        fi
        printf '  %s %s %s %s\n' "$pointer" "$mark" "$name" "${C_DIM}${SUMMARY[${COMPONENTS[$i]}]}${C_RESET}"
    done
    printf '%s\n' "${C_DIM}Up/Down move · space toggle · enter continue · q quit${C_RESET}"
}

pick_components() {
    local -a state=()
    local i key rest cursor=0
    for _ in "${COMPONENTS[@]}"; do state+=(1); done

    show_cursor() { tput cnorm 2>/dev/null || true; }
    trap show_cursor EXIT
    tput civis 2>/dev/null || true

    draw_picker
    while true; do
        IFS= read -rsn1 key || true
        case "$key" in
            $'\e')   # start of an escape sequence: read the rest and look for an arrow key
                IFS= read -rsn2 -t 0.05 rest 2>/dev/null || true
                case "$rest" in
                    '[A' | 'OA') cursor=$(( (cursor - 1 + ${#COMPONENTS[@]}) % ${#COMPONENTS[@]} )) ;;
                    '[B' | 'OB') cursor=$(( (cursor + 1) % ${#COMPONENTS[@]} )) ;;
                esac ;;
            ' ') state[cursor]=$(( 1 - state[cursor] )) ;;
            '') break ;;
            q | Q) exit 130 ;;
        esac
        # redraw in place: the header and the hint line plus one line per component
        tput cuu "$(( ${#COMPONENTS[@]} + 2 ))" 2>/dev/null || true
        tput ed 2>/dev/null || true
        draw_picker
    done
    show_cursor
    trap - EXIT

    SELECTED=()
    for i in "${!state[@]}"; do
        if [ "${state[$i]}" = 1 ]; then SELECTED[${COMPONENTS[$i]}]=1; fi
    done
    if [ ${#SELECTED[@]} -eq 0 ]; then
        printf 'Nothing selected, nothing to do.\n'
        exit 0
    fi
}

# --- Steps --------------------------------------------------------------------
collect_packages() {
    local c
    PACKAGES_TO_INSTALL=()
    for c in common "${COMPONENTS[@]}"; do
        if [ "$c" = common ] || is_selected "$c"; then
            # shellcheck disable=SC2206  # word splitting is intended
            local list=(${PACKAGES[$c]})
            PACKAGES_TO_INSTALL+=("${list[@]}")
        fi
    done
    # drop duplicates, keep the order
    mapfile -t PACKAGES_TO_INSTALL < <(printf '%s\n' "${PACKAGES_TO_INSTALL[@]}" | awk '!seen[$0]++')
}

install_packages() {
    collect_packages
    if command -v dnf >/dev/null 2>&1; then
        info "System packages"
        detail "sudo dnf install -y ${PACKAGES_TO_INSTALL[*]}"
        sudo dnf install -y "${PACKAGES_TO_INSTALL[@]}"
    else
        warn "dnf not found, system packages were not installed. Install them yourself:"
        warn "${PACKAGES_TO_INSTALL[*]}"
    fi
}

# Replace <home path> with a relative symlink to <repo path>. A real file or
# directory in the way is moved aside to "<path>.bak.<time>", never deleted.
link() {  # link <path in this repository> <path relative to $HOME>
    local src="$ROOT/$1" dst="$HOME/$2" bak state="linked"
    mkdir -p "$(dirname "$dst")"
    if [ -L "$dst" ] && [ "$dst" -ef "$src" ]; then
        state="in place"
    elif [ -e "$dst" ]; then
        bak="$dst.bak.$(date +%s)"
        mv "$dst" "$bak"
        state="linked, the old one moved to $bak"
        if [ -d "$bak" ]; then
            warn "$2 was a real directory; compare it with the repo if in doubt"
        elif ! diff -q "$bak" "$src" >/dev/null 2>&1; then
            warn "$2 was a plain file that DIFFERS from the repo; compare it with $bak"
        fi
    fi
    ln -sfn "$(realpath --relative-to="$(dirname "$dst")" "$src")" "$dst"
    detail "link ~/$2: $state"
}

# Clone <url> into <dir> unless it is already there.
clone() {  # clone <dir> <url> [git clone options]
    local dest="$1" url="$2" name
    name="$(basename "$dest")"
    name="${name#.}"
    if [ -e "$dest" ]; then
        detail "$name: already present"
    else
        git clone -q "${@:3}" "$url" "$dest"
        detail "$name: cloned"
    fi
}

ensure_font() {
    # fc-list is asked for the family itself: piping it into "grep -q" under
    # pipefail could cut fc-list short and report a missing font.
    if [ -n "$(fc-list "$FONT")" ]; then
        detail "font $FONT: already installed"
        return 0
    fi
    local tmp progress
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    if [ -t 2 ]; then progress=--progress-bar; else progress=--silent; fi
    detail "font $FONT: downloading"
    curl -fL "$progress" -o "$tmp/font.zip" "$FONT_URL"
    mkdir -p "$HOME/.local/share/fonts/IosevkaTerm"
    # The archive holds three variants of ~380 MB each; the configs only use Mono.
    unzip -oq "$tmp/font.zip" 'IosevkaTermNerdFontMono-*.ttf' -d "$HOME/.local/share/fonts/IosevkaTerm"
    rm -rf "$tmp"
    trap - EXIT
    fc-cache -f
}

setup_zsh() {
    clone "$OMZ" https://github.com/ohmyzsh/ohmyzsh.git
    clone "$CUSTOM/themes/powerlevel10k" https://github.com/romkatv/powerlevel10k.git --depth=1
    # The only external plugin in the plugins=(...) line of .zshrc.
    clone "$CUSTOM/plugins/autoswitch_virtualenv" https://github.com/MichaelAquilina/zsh-autoswitch-virtualenv.git
}

setup_tmux() {
    # TPM lives where the "run" line of tmux.conf expects it. It installs the
    # plugins listed there through their own @plugin lines.
    clone "$HOME/.config/tmux/plugins/tpm" https://github.com/tmux-plugins/tpm.git
    "$HOME/.config/tmux/plugins/tpm/bin/install_plugins" | sed 's/^/  /'
}

setup_nvim() {
    # lazy.nvim and Mason install plugins, LSP servers and formatters on first start.
    ensure_font   # the status line and the icons need it
}

setup_alacritty() {
    ensure_font
}

setup_gnome() {
    # The dump has only preferences, no paths or per-machine ids, so loading it
    # over the current values changes the listed keys and leaves the rest alone.
    # It also includes the list of enabled Shell extensions; the extensions
    # themselves still have to be installed (Extension Manager or
    # gnome-extensions install). run-or-raise shortcuts are linked above.
    if command -v dconf >/dev/null 2>&1; then
        dconf load / < "$ROOT/gnome/gnome.dconf"
        detail "dconf: settings loaded from gnome/gnome.dconf"
    else
        warn "dconf not found, GNOME settings were not loaded"
    fi
}

set_login_shell() {
    local zsh_path
    zsh_path="$(command -v zsh)"
    if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_path" ]; then
        # chsh asks for a password, so it only works from a real terminal.
        if [ -t 0 ] && [ -t 1 ]; then
            info "Login shell"
            detail "setting it to $zsh_path, it will ask for your password"
            chsh -s "$zsh_path" || warn "chsh failed. Change it manually: chsh -s $zsh_path"
        else
            warn "The login shell is not zsh. Change it with: chsh -s $zsh_path"
        fi
    fi
}

# --- Main ---------------------------------------------------------------------
for arg in "$@"; do
    case "$arg" in
        --zsh | --tmux | --nvim | --alacritty | --gnome) SELECTED[${arg#--}]=1 ;;
        --all) select_all ;;
        --list) list_components; exit 0 ;;
        -h | --help) usage; exit 0 ;;
        *) die "unknown option: $arg (see --help)" ;;
    esac
done

banner
printf '\n'

if [ ${#SELECTED[@]} -eq 0 ]; then
    if [ -t 0 ] && [ -t 1 ]; then
        pick_components
    else
        select_all
    fi
fi

info "Selected: $(selected_names)"
install_packages

# Links go first: the tmux config directory has to exist before TPM is cloned into it.
for component in "${COMPONENTS[@]}"; do
    if is_selected "$component"; then
        info "$component"
        # shellcheck disable=SC2153  # word splitting is intended
        for entry in ${LINKS[$component]}; do link "${entry%%:*}" "${entry#*:}"; done
        "setup_$component"
    fi
done

if is_selected zsh; then set_login_shell; fi

printf '\n'
ok "Done. Open a new terminal to pick up the changes."
