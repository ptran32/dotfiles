# dotfiles

![Desktop setup](assets/desktop.png)

Personal macOS and Linux configuration managed with [chezmoi](https://www.chezmoi.io/). The source files are in [home/](home).

> **Use at your own risk.** Review the configuration and scripts before running `./install`. This repo applies shell, Git, and Neovim settings and runs scripts that install packages. On Linux, package installation may use `sudo`. Applying it can replace existing files, including Stow symlinks.

## Install

On macOS, install [Homebrew](https://brew.sh/) first. Then:

```sh
git clone https://github.com/ptran32/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install
```

## Profiles

Choose a **personal** or **work** profile during setup. Both profiles share these tools, grouped by purpose:

- **Core:** Git, zsh, Neovim, chezmoi
- **Shell:** Starship
- **Editors and file browsing:** Neovim, Hunk, Yazi, Rex
- **Language servers and formatters:** Bash, Docker, Lua, Python, Terraform, TypeScript, JSON, and YAML tooling, plus Prettier, Ruff, shfmt, and StyLua
- **Development:** Git Delta, lig, pyenv, Tree-sitter, uv
- **Kubernetes and Terraform:** Helm, Helm LS, k9s, kubectl, tfenv
- **JavaScript:** Node.js, npm
- **System and command-line utilities:** tree, bat, btop, fd, file, fzf, glow, httpie, jq, kubectx, lsd, Pygments, ripgrep, tig, wget, wl-copy, xclip, and zoxide

The **personal** profile adds AWS CLI, nowplaying-cli, agy, Claude Code, Codex, GitHub CLI, OpenCode, Borders, Fastfetch, SketchyBar, and the OrbStack, Raycast, and AeroSpace desktop apps. It also enables the FelixKratz Homebrew tap. SketchyBar and its configuration are macOS-only. The **work** profile uses the shared tools only. See [package-lists.toml](home/package-lists.toml) for the complete lists and platform-specific package mappings.

To change profiles later, edit `profile` in `~/.config/chezmoi/chezmoi.toml` and run `chezmoi apply`.

## Everyday usage

```sh
chezmoi update     # pull from GitHub and apply
```

For Neovim plugin updates, run `:lua vim.pack.update()`, review and write the confirmation buffer, then restart Neovim. Save the updated lockfile to the dotfiles repo with:

```sh
chezmoi re-add ~/.config/nvim/nvim-pack-lock.json
```

Commit and push the lockfile change to GitHub to share it with your other machines.

