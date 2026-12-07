#!/usr/bin/env bash
# Установка окружения из этого репозитория. Повторный запуск безопасен:
# всё, что уже установлено, пропускается.
#
#   ./install.sh
#
# Порядок: 1) системные пакеты (dnf)          2) ссылки на свои конфиги
#          3) стороннее через git (плагины)   4) шрифт через curl
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info() { echo "==> $*"; }
warn() { echo "!! $*" >&2; }

# --- 1. Системные пакеты -----------------------------------------------------
# Рядом с каждым — зачем он нужен.
PACKAGES=(
    git curl unzip                 # установка плагинов; загрузки Mason в nvim
    zsh tmux neovim alacritty      # сами программы
    zoxide                         # переходы по каталогам в .zshrc
    procps-ng gawk                 # free и vmstat в строке статуса tmux (sysmon.sh)
    fzf ripgrep                    # поиск в nvim (fzf-lua)
    gcc gcc-c++                    # сборка парсеров treesitter в nvim
    nodejs npm                     # pyright, bashls, json-lsp — Mason ставит их через npm
    wl-clipboard                   # системный буфер обмена в nvim на Wayland
)

if command -v dnf >/dev/null 2>&1; then
    info "Установка системных пакетов"
    sudo dnf install -y "${PACKAGES[@]}"
else
    warn "dnf не найден, системные пакеты не устанавливались. Нужно поставить самостоятельно:"
    warn "  ${PACKAGES[*]}"
fi

# --- 2. Ссылки на свои конфиги -----------------------------------------------
# Файл на месте будущей ссылки не затирается, а переносится рядом с суффиксом .bak.<время>.
link() {  # link <путь внутри репозитория> <путь относительно домашнего каталога>
    local src="$ROOT/$1" dst="$HOME/$2"
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && [ ! "$dst" -ef "$src" ]; then
        local bak="$dst.bak.$(date +%s)"
        mv "$dst" "$bak"
        if [ -d "$bak" ]; then
            warn "$dst был обычным каталогом; перенесён в $bak"
        elif diff -q "$bak" "$src" >/dev/null 2>&1; then
            warn "$dst был обычным файлом, совпадающим с репозиторием; перенесён в $bak"
        else
            warn "$dst был обычным файлом и ОТЛИЧАЕТСЯ от репозитория; перенесён в $bak — сверь изменения"
        fi
    fi
    ln -sfn "$(realpath --relative-to="$(dirname "$dst")" "$src")" "$dst"
}

info "Ссылки на конфиги"
for f in .zshrc .zprofile .p10k.zsh; do
    link "zsh/$f" "$f"
done
for tool in tmux nvim alacritty; do
    link "$tool/.config/$tool" ".config/$tool"
done

# --- 3. Стороннее: способы и места из документации этих проектов --------------
OMZ="$HOME/.oh-my-zsh"
CUSTOM="$OMZ/custom"

clone() {  # clone <куда> <откуда> [ключи git clone]
    local dest="$1" url="$2"
    if [ -e "$dest" ]; then
        info "уже установлено: $dest"
    else
        git clone "${@:3}" "$url" "$dest"
    fi
}

info "Oh My Zsh, p10k и плагин zsh"
clone "$OMZ" https://github.com/ohmyzsh/ohmyzsh.git
clone "$CUSTOM/themes/powerlevel10k" https://github.com/romkatv/powerlevel10k.git --depth=1
# Внешний плагин из строки plugins=(...) в .zshrc; остальные плагины этой строки идут в комплекте с Oh My Zsh.
clone "$CUSTOM/plugins/autoswitch_virtualenv" https://github.com/MichaelAquilina/zsh-autoswitch-virtualenv.git

info "TPM и плагины tmux"
# TPM лежит там, куда указывает строка run в tmux.conf. Плагины из строк @plugin ставит сам TPM.
clone "$HOME/.config/tmux/plugins/tpm" https://github.com/tmux-plugins/tpm.git
"$HOME/.config/tmux/plugins/tpm/bin/install_plugins"

# --- 4. Шрифт терминала (alacritty) и иконок nvim -----------------------------
FONT="IosevkaTerm Nerd Font Mono"

info "Шрифт $FONT"
# fc-list спрашиваем о самом семействе: конвейер с grep -q под pipefail рвал fc-list и давал ложное «нет».
if [ -n "$(fc-list "$FONT")" ]; then
    info "уже установлен"
else
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    [ -t 1 ] && progress=--progress-bar || progress=--silent
    curl -fL $progress -o "$tmp/font.zip" \
        "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IosevkaTerm.zip"
    mkdir -p "$HOME/.local/share/fonts/IosevkaTerm"
    # В архиве три варианта шрифта по ~380 МБ; в alacritty используется только Mono.
    unzip -oq "$tmp/font.zip" 'IosevkaTermNerdFontMono-*.ttf' -d "$HOME/.local/share/fonts/IosevkaTerm"
    fc-cache -f
fi

# --- Итог ----------------------------------------------------------------------
info "Готово. Новые терминалы подхватят настройки."
zsh_path="$(command -v zsh)"
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_path" ]; then
    # chsh спрашивает пароль, поэтому работает только из настоящего терминала.
    if [ -t 0 ] && [ -t 1 ]; then
        info "Оболочка входа по умолчанию меняется на zsh (спросит пароль)"
        chsh -s "$zsh_path" || warn "chsh не удался. Сменить вручную: chsh -s $zsh_path"
    else
        warn "Оболочка входа по умолчанию не zsh. Сменить: chsh -s $zsh_path"
    fi
fi
