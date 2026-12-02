# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level folder is a
"package" laid out like `$HOME`; stow symlinks it into the parent of this folder.

| package   | links to                                                            |
|-----------|---------------------------------------------------------------------|
| `lazyvim` | `~/.config/nvim`                                                    |
| `tmux`    | `~/.tmux.conf`, `~/.tmux/{keymaps,plugins}.conf`, `~/.tmux/scripts` |
| `ghostty` | `~/.config/ghostty`                                                 |
| `zsh`     | `~/.zshrc`                                                          |

## Setup on a new machine

```sh
git clone <repo> ~/dotfiles && cd ~/dotfiles
brew install stow

# oh-my-zsh is NOT in this repo (it's an upstream clone). Install it first, keeping
# our .zshrc (the installer would otherwise create its own and block stow):
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc

stow lazyvim ghostty tmux zsh
```

Remove a package with `stow -D <name>`.

## Notes

- tmux plugins are installed by TPM (`prefix + I`) into `~/.tmux/plugins`, which is not tracked.
- The Homebrew `ghostty` cask only installs the `.app`; `.zshrc` adds
  `/Applications/Ghostty.app/Contents/MacOS` to `PATH` so the `ghostty` command works.
- Neovim plugins are restored by lazy.nvim from `lazyvim/.config/nvim/lazy-lock.json`;
  Mason tools install from `lazyvim/.config/nvim/lua/plugins/mason.lua`.
