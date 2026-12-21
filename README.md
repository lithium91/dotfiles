```
██╗     ██╗████████╗██╗  ██╗██╗██╗   ██╗███╗   ███╗ █████╗  ██╗
██║     ██║╚══██╔══╝██║  ██║██║██║   ██║████╗ ████║██╔══██╗███║
██║     ██║   ██║   ███████║██║██║   ██║██╔████╔██║╚██████║╚██║
██║     ██║   ██║   ██╔══██║██║██║   ██║██║╚██╔╝██║ ╚═══██║ ██║
███████╗██║   ██║   ██║  ██║██║╚██████╔╝██║ ╚═╝ ██║ █████╔╝ ██║
╚══════╝╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝ ╚══════╝  ╚═╝
```

# lithium91's dotfiles

My configuration for **zsh**, **tmux**, **Neovim**, **Alacritty** and **GNOME**, plus one
`install.sh` that sets it all up on a fresh Fedora machine: system packages,
third-party plugins and fonts, and links to the configs kept in this repository.

![Choosing the components to install](docs/picker.png)

<details>
<summary>The rest of the run, after the picker</summary>

![The installation log](docs/install.png)

</details>

## What's inside

| Component | Config                           | Third-party                                             | Fedora packages                                                        |
|-----------|----------------------------------|---------------------------------------------------------|------------------------------------------------------------------------|
| zsh       | `.zshrc` `.zprofile` `.p10k.zsh` | Oh My Zsh, Powerlevel10k, zsh-autoswitch-virtualenv     | `zsh` `zoxide`                                                         |
| tmux      | `.config/tmux`                   | TPM, tmux-sensible, vim-tmux-navigator                  | `tmux` `procps-ng` `gawk`                                              |
| Neovim    | `.config/nvim`                   | lazy.nvim plugins, LSP servers and formatters via Mason | `neovim` `fzf` `ripgrep` `gcc` `gcc-c++` `nodejs` `npm` `wl-clipboard` |
| Alacritty | `.config/alacritty`              | IosevkaTerm Nerd Font Mono                              | `alacritty`                                                            |
| GNOME     | `gnome/gnome.dconf` `gnome/.config/run-or-raise` | GNOME Shell extensions (install separately) | `dconf`                                                                |

Every run also installs `git`, `curl` and `unzip`. Where one component needs the
programs of another (Alacritty's config opens zsh inside tmux), their packages
are listed for both.

## Requirements

- Fedora with `dnf` and sudo access. On another distribution the script still
  links the configs and installs the third-party parts, but only prints the
  packages instead of installing them.
- Internet access: the plugins and the font are downloaded on first run.

## Installation

```bash
git clone https://github.com/lithium91/dotfiles.git ~/.local/share/dotfiles
~/.local/share/dotfiles/install.sh
```

The folder can live anywhere, but keep it where it was when you ran the script:
the links in the home directory are relative to it.

Nothing gets lost on a machine that already has these configs. A file or
directory in the way of a link is moved aside to `<name>.bak.<timestamp>`.

## Usage

```text
./install.sh                 pick the components interactively
./install.sh --zsh --tmux    install only the listed components
./install.sh --all           install everything, no questions
./install.sh --list          show what each component pulls in
./install.sh --help
```

In the picker, `Up` and `Down` move, `Space` toggles, `Enter` starts and `q`
quits. Without a terminal, for example from another script, everything is
installed.

## What the installer does

For each selected component, in this order:

1. **Packages.** One `sudo dnf install` for the whole selection.
2. **Links.** `~/.zshrc`, `~/.config/nvim` and so on become relative links into
   this repository.
3. **Third-party code.** Installed the way its own project documents, in its
   usual place outside this repository: Oh My Zsh, Powerlevel10k, TPM with its
   plugins, and the font.

When zsh is selected and the script runs from a terminal, it also makes zsh the
login shell (`chsh` asks for the password).

The script is safe to re-run: whatever is already in place is skipped.

## Installed on first start

The installer leaves these to the programs that own them:

- Neovim plugins, LSP servers and formatters: lazy.nvim and Mason, when Neovim
  is started for the first time.
- `gitstatusd` for Powerlevel10k: when the shell is started for the first time.

## Updating third-party code

| What                                       | How to update                                            |
|--------------------------------------------|----------------------------------------------------------|
| Oh My Zsh                                  | `omz update`                                             |
| Powerlevel10k and the zsh plugin           | `git pull` in their folders under `~/.oh-my-zsh/custom/` |
| tmux plugins                               | `prefix` + `U`; the prefix is `Ctrl-s`                   |
| Neovim plugins, LSP servers and formatters | `:Lazy update` and `:MasonUpdate`                        |

## Making changes

A file in the home directory is a link to its copy in this repository, so it can
be edited from either side and committed from the repository folder.

GNOME preferences live in dconf rather than in a config file, so the `gnome`
component stores a `dconf dump` of the desktop, shell and keybindings settings
in `gnome/gnome.dconf` and loads it with `dconf load /` on install. That dump
also contains the list of enabled Shell extensions, but not the extensions
themselves: install them with Extension Manager or `gnome-extensions install`
on a new machine, then log out and back in. To save dconf changes made on a
machine back into the repository:

```bash
dconf dump /org/gnome/ > /tmp/gnome.ini
# copy the sections you want into gnome/gnome.dconf, then commit
```

The only extension with a settings file in this setup is **Run or raise**: its
shortcuts are in `gnome/.config/run-or-raise/shortcuts.conf` and are linked to
`~/.config/run-or-raise` like any other config. AppIndicator and Grand Theft
Focus keep their defaults. Edit the file in the repository (or through the link)
and toggle the extension off and on to reload the shortcuts; commit from the
repository folder.

`p10k configure` is the one exception. If `.zshrc` lacks the lines the wizard
looks for, it rewrites the file from scratch, and the link turns into a regular
file. Then move the file back to `zsh/.zshrc` and run `install.sh` again.

## Layout

```text
~/.local/share/dotfiles
├── install.sh
├── zsh/
│   ├── .zshrc
│   ├── .zprofile
│   └── .p10k.zsh
├── tmux/.config/tmux/
├── nvim/.config/nvim/
├── alacritty/.config/alacritty/
└── gnome/
    ├── gnome.dconf
    └── .config/run-or-raise/shortcuts.conf
```

Each folder mirrors the paths of the home directory. To manage one more program
the same way, add such a folder and register it in the `COMPONENTS`, `SUMMARY`,
`PACKAGES` and `LINKS` tables at the top of `install.sh`.

## Notes

- **Text console.** A virtual console (`Ctrl+Alt+F3` and the like) has no font
  with icons, so `.zshrc` switches to a plain prompt there on its own.
- **Clipboard.** `Ctrl+Shift+V` is not pasted by Alacritty itself: `alacritty.toml`
  sends it as CSI-u (`\u001b[86;6u`) and `tmux.conf` decides what happens. In a
  pane running `pi` the key is passed through, so pi pastes images, files and
  text from the system clipboard itself; in every other pane tmux pastes the
  Wayland clipboard (`wl-paste` + `paste-buffer -p`), including the
  pass-through table used with a nested remote tmux.
- **Nested tmux.** Alacritty starts directly inside a per-host tmux session
  (`tmux new-session -A -s "$(hostname -s)"`). On the local machine (when
  `$SSH_CONNECTION` is unset), `Alt-f` zooms the current pane, hides the local
  status bar, and switches `key-table` to `off` so all keys pass through to a
  nested remote tmux; pressing `Alt-f` again restores local control (`Ctrl-s`).
  Over SSH, the `Alt-f` bindings are skipped and the status bar turns
  `brightyellow` so local and remote sessions stay distinct with the same config.
