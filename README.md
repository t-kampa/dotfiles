# dotfiles

macOS setup: Homebrew packages plus tool configs, symlinked with [GNU Stow](https://www.gnu.org/software/stow/).

Apple Silicon only: scripts and configs expect Homebrew at `/opt/homebrew`.

## Layout

| Path          | What happens with it                                             |
| ------------- | ---------------------------------------------------------------- |
| `install.sh`  | Run once on a new Mac (safe to re-run)                           |
| `Brewfile`    | Formulae and casks, installed by `brew bundle`                   |
| `home/`       | One folder per tool, symlinked into `$HOME` — the repo owns it   |
| `templates/`  | Copied once, then the app owns it                                |

## home/

Symlinked into `$HOME`, the repo owns it. One folder per tool, mirroring its target path under `$HOME`:
`home/<tool>/.config/<tool>/config` → `~/.config/<tool>/config`.

Exception: `home/<tool>/setup.sh` is not linked. `install.sh` runs it once after linking, for setup that a config file can't do. Each `setup.sh` is safe to re-run on its own: `bash home/<tool>/setup.sh`.

### fish

- `config.fish` — environment only: Homebrew, PATH, tool init
- `conf.d/*.fish` — aliases and functions, one file per topic. Loaded before `config.fish`, so they must not call binaries at load time
- `functions/*.fish` — autoloaded functions, one per file
- `fish_plugins` — fisher plugin list
- `setup.sh` — sets fish as login shell (asks for your password), installs the plugins, installs Node LTS via nvm and pins it as default (skipped if a default is already pinned)
- Manual after install: open a new terminal and run `tide configure` (prompt settings are not tracked)

### git

- `.gitconfig` — shared settings, includes `~/.gitconfig.local`
- `.config/git/ignore` — global gitignore (git reads this path by default, no `core.excludesfile` needed)
- `setup.sh` — asks for name and email, writes `~/.gitconfig.local` (git-ignored)

### iterm2

- `.config/iterm2/com.googlecode.iterm2.plist` — all iTerm2 settings (XML). Machine-local state (`NoSync*` keys) is not included
- `setup.sh` — tells iTerm2 to load its settings from `~/.config/iterm2` (applies on next start)
- Save mode is "Manual": after changing settings in iTerm2, click Settings → General → Settings → "Save Now" to write them to the repo

## templates/

Copied once, then the app owns it. Used for apps that rewrite their own settings, which would turn every UI change into a repo diff if symlinked.

### vscode

See [templates/vscode/README.md](templates/vscode/README.md).

### zed

See [templates/zed/README.md](templates/zed/README.md).

## New Mac

```bash
xcode-select --install   # Command Line Tools (git); wait until the dialog has finished
git clone https://github.com/t-kampa/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` installs Homebrew and the Brewfile, then for each tool in `TOOLS`: links `home/<tool>/` and runs its `setup.sh`. Afterwards do the manual steps listed per tool under [home/](#home).

## Adding a tool

Move existing config files into `home/<tool>/` and symlink them back:

```fish
stow-adopt <tool> <path> [...]   # relative to ~ or ~/..., from any directory
# e.g. stow-adopt fish .config/fish/config.fish .config/fish/fish_plugins
```

Moves the originals to `.bak` and restores them if stow reports a conflict. Then:

1. Add the tool to `TOOLS` in `install.sh`
2. Add `home/<tool>/setup.sh` if it needs one-time setup
3. Describe it under [home/](#home)

Always use `stow --no-folding --ignore='^setup\.sh' -d home`:

- without `--no-folding`, stow links whole directories like `~/.config` into this repo when they don't exist yet
- `--ignore` is a suffix regex matched against the path inside the package; the `^` restricts it to `setup.sh` at the package root
