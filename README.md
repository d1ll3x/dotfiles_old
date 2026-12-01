# 🏠 dotfiles

My dotfiles, deployed with [mise](https://mise.jdx.dev).
Works on Arch, Debian, Fedora and WSL2.

> ⚠️ These are personal dotfiles: read `mise/` before running anything. Bootstrap installs
> packages with `sudo` and changes your login shell to zsh.

## 🚀 Setup

### 1. Install git and mise

Install `git` with your package manager (`pacman`, `apt` or `dnf`), then
[install mise](https://mise.jdx.dev/bootstrap/setup.html#install-and-authenticate):

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
```

### 2. Bootstrap

Pick the profile, `personal` or `work`:

```sh
mise -E personal bootstrap --save-env \
  --from https://github.com/d1ll3x/dotfiles.git \
  --from-dir ~/projects/github.com/d1ll3x/dotfiles --config-dir mise
```

Bootstrap clones this repo, links `~/.config/mise` to its `mise/` folder, installs zsh and the
pinned tools, links the configs (existing files are never overwritten) and restores the zsh and
neovim plugins. `--save-env` remembers the profile, so later runs need no `-E`.

### 3. Authenticate and set your identity

Run this after bootstrap: the tracked `gh` config is linked by then, and the git credential
helper is already in `git/config`.

```sh
gh auth login --hostname github.com --git-protocol https --web
```

Name, email and signing key stay out of git, in `~/.config/git/config.local`:

```sh
git config --file ~/.config/git/config.local user.name "Your Name"
git config --file ~/.config/git/config.local user.email "you@example.com"
git config --file ~/.config/git/config.local user.signingkey ~/.ssh/id_ed25519.pub
```

Open a new terminal: your login shell is now zsh.

### Update a machine

```sh
mise bootstrap --update --self-update
```

Updates mise, fast-forwards the checkout, then reapplies everything: packages, configs, tools and plugins.

## 📦 Tool versions

Every tool is pinned, AI tools (`claude`, `copilot`) included. [Renovate](https://docs.renovatebot.com/modules/manager/mise/)
bumps them and `mise.lock` files lock the checksums. Minor and patch bumps merge automatically
once CI passes; majors wait for review. Releases wait 3 days before Renovate picks them up, AI tools 6 hours.

mise itself: `min_version` in `mise/config.toml` warns when a machine is older than the version CI
uses. Renovate bumps it together with the CI pin.

## ✅ Code checks

[hk](https://hk.jdx.dev) formats, lints and scans for secrets on commit (`hk.pkl`) and runs the tests on push.
Its tools are pinned in the root `mise.toml`. Once per checkout:

```sh
mise install && hk install --mise
```

Day to day: `mise run fmt`, `mise run lint`, `mise run test`.

## 🔧 FAQ

| Task                          | Command                                                                                                                                                                             |
| ----------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Add a file to an existing app | `mise dot add --group nvim ~/.config/nvim/lua/plugins/foo.lua`                                                                                                                      |
| Add a new app                 | `mkdir <repo>/foo`, add `foo = { target = "~/.config/foo" }` to `mise/conf.d/dotfiles.toml`, then `mise dot add --group foo ~/.config/foo/config`                                   |
| Add a tool for every machine  | `mise use -g --pin <tool>`                                                                                                                                                          |
| Add a profile-only tool       | add it to `mise/config.<profile>.toml`                                                                                                                                              |
| Update this machine           | `mise bootstrap --update --self-update`                                                                                                                                             |
| See what's out of sync        | `mise dot status`                                                                                                                                                                   |
| Put an agent script on PATH   | add it to `agents/scripts/`, `chmod +x` it, then add `"~/.local/bin/<name>" = { source = "scripts/<name>" }` under `[dotfile_groups.agents.entries]` in `mise/conf.d/dotfiles.toml` |
| Remove an agent script        | delete it and change its entry to `"~/.local/bin/<name>" = { mode = "absent" }`: `mise dot apply` does not prune removed entries                                                    |
