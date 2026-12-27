# Changelog

Notable changes to the project. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[semantic versioning](https://semver.org/).

## [Unreleased]

**To update:** pull `~/dotfiles-windows` first and this repo after it. The
second pull runs `install.sh`, which links the current Claude Code layer. It
needs Claude Code 2.1.295 or later (`claude --version`), which `bootstrap.sh`
only installs when it is missing: update an older one with `claude update`. If
Claude Code stops every command because a hook is missing, run `./install.sh`
from `~/dotfiles` in a normal terminal.

### Added

- `install.sh` removes the links in `~/.claude` to files the Claude Code layer
  no longer has, and `--check` reports them.
- `uninstall.sh` takes the layer's hooks out of `~/.claude/settings.json`.
  Without their files they would stop every command of Claude Code.

### Changed

- The documentation is in English only, and long tables are shorter or lists.
- The Claude Code layer is the current one of dotfiles-windows: one guard for
  every command (`floor-guard`), `follow-ci` and `session-sync`.

### Removed

- The Spanish copy of each document (`X.es.md`) and the language selectors.
- The task panel: `docs/tasks.md`, `.claude/panel.json` and its format check.
  Pending work is one GitHub issue per task.

## [2.1.0] - 2026-11-25

The git identity no longer comes from the repo, so a 2.0.0 clone loses it
after `git pull`: run `./bootstrap.sh` (or pass your own `--git-name` and
`--git-email`) to write it to `~/.gitconfig.local`. Then run
`sudo ./70-system/setup.sh` to install the new `anon-harden`.

### Added

- `SECURITY` and `CODE_OF_CONDUCT` in English and Spanish, a pull request
  template and issue forms for bugs and features, with blank issues off and a
  link to the private vulnerability report.

### Changed

- The README follows the documentation standard shared with dotfiles-windows:
  Structure, How it works, Getting started, Usage, Troubleshooting,
  Documentation, Contributing, Security and License, with the header links
  under the same names. `CONTRIBUTING` uses the standard sections.
- The git identity leaves the public repo: `15-git/gitconfig` keeps only what
  can be public, and `bootstrap.sh` writes the name and email to
  `~/.gitconfig.local` from `--git-name` and `--git-email` (the owner's by
  default) when the machine has none. A fork commits under its own name, and
  `install.sh --check` reports a missing identity.
- `tools/check.sh` fails if a file a public repo carries is missing
  (`check-docs --community public`), and CI checks out the dotfiles-windows
  commit that adds it.
- The anonymity toggle asks in rofi before anonsurf closes an open browser or
  client, checks the Tor exit for up to a minute instead of once, and runs one
  change at a time. The ghost turns orange while Tor connects.
- `anon-harden down` puts back the IPv6 policies there were before `up`
  instead of forcing `ACCEPT`.
- The `settarget` target and the `demo` mode live in `~/.local/state/dotfiles`
  instead of `~/.config/bin`: they are state, not configuration. `install.sh`
  moves an existing target and removes the unused `anon_state`.
- `docs/anonymity` covers what it does not protect: browsing without Tor
  Browser, Tor on the same machine (Whonix as the alternative) and the MAC
  behind VMware's NAT.

### Fixed

- polybar's ghost read a state file that outlived a reboot or a manual
  `sudo anonsurf stop`, so it could stay green with no anonymity. It now reads
  `anonsurfd`'s state from systemd.
- `bootstrap.sh --dry-run` left files in `~`: starting `codium` to list its
  extensions created VSCodium's profile, cache and a device ID, and
  `nvim --version` a log. It now reads VSCodium's extension registry and sends
  Neovim's log to `/dev/null`, so a dry run creates nothing.

## [2.0.0] - 2026-11-25

The components moved into numbered folders, so the paths of a 1.0.0 clone
change: after `git pull`, run `./install.sh` once to relink them.

### Added

- README header with the Dotfiles Parrot logo (light and dark theme),
  section links and badges, following the same recipe as dotfiles-windows.
- `tools/test-install.sh`: runs `install.sh` and `uninstall.sh` against a
  throwaway `HOME` (link states, backups, restore after a failed `ln`, signing
  key, idempotence). `tools/check.sh` runs it and the task panel format check.
- `.github/dependabot.yml`: one grouped monthly pull request for the CI
  actions, with a 7-day cooldown, as in dotfiles-windows.
- `install.sh --dry-run` shows what it would link, back up or change without
  touching anything; `install.sh --check` reports the state of every link and
  of `~/.claude/settings.json` and exits with 1 if something is wrong.
- `15-git/gitconfig`, linked as `~/.gitconfig`: identity and signing shared
  with Windows. `install.sh` carries an existing signing key to
  `~/.gitconfig.local` before linking.
- `githooks/post-merge`: each `git pull` with changes runs `install.sh` again.
- `bootstrap.sh --dry-run`, a step that clones dotfiles-windows, `gh` from apt,
  and pnpm and Claude Code at pinned versions.
- `.gitattributes` keeps LF line endings in every clone, and `tools/check.sh`
  fails on CRLF.
- Full documentation in English and Spanish: each `X.md` document (English,
  the one GitHub shows) has its `X.es.md` pair, with a language selector.
  This covers the README, `CONTRIBUTING`, this changelog, `docs/` and the
  READMEs of `system/` and `claude/`. `tools/check.sh` (`tools/check-docs.py`)
  fails if a pair is missing or if they differ in structure, links or code
  blocks.
- Global Claude Code layer (`claude/`), the same as in dotfiles-windows:
  `CLAUDE.md` with the Linux specifics, status line, a hook that enforces
  editing with Edit/Write and a `settings.json` template (secrets in
  `deny`/`ask`). `install.sh` links it and creates `settings.json` if it is
  missing; `tools/check.sh` watches its line budget.
- `uninstall.sh`: removes the repo's links and restores the
  `.pre-dotfiles.bak` copies; `--dry-run` shows what it would do without
  changing anything. The link list moves to `lib/links.sh`, shared with
  `install.sh`.
- polybar: power button, alone in the right corner. It opens a rofi menu
  (power off, reboot, log out) that uses `systemctl`, so the VM is never
  powered off abruptly (a cut like that left empty git objects).
- Nautilus file manager with the Monokai Soda palette (`gtk/`): it opens with
  `Super+E` or by clicking the Parrot logo. File indexer disabled, no
  animations and `VMShare` in the sidebar.
- Versioned VSCodium settings (`vscodium/`): code with Monokai, interface
  with the system palette, no telemetry and workspace trust enabled.
- `bootstrap.sh` installs VSCodium and its 28 extensions from Open VSX
  (`vscodium/extensions.txt`), only the missing ones.
- Global formatting style (`format/`): `~/.prettierrc.json` and
  `~/.editorconfig` for projects without their own configuration (tabs,
  double quotes, 100 columns). A project with its own never uses the global
  one. The repo has its own `.prettierrc.json` and `.prettierignore`.
- Demo mode for screenshots and videos: `demo on` makes polybar (Ethernet,
  VPN, target) and the prompt of every open terminal show fake data;
  `demo off` brings back the real data.
- Prompt with `POSH_NAME`, the same as on Windows: it shows that name instead
  of the user name, in the window title too.
- Global Claude Code hook `block-forbidden-commands`, the same as in
  dotfiles-windows: it denies write git commands and `prettier --write` with
  a glob, and asks for confirmation before a recursive delete outside
  temporary folders.
- The rest of the Claude Code layer of dotfiles-windows: the
  `reply-in-spanish` hook (blocks a reply written in English), the task
  artifact template, output limits in the `settings.json` template and new
  `CLAUDE.md` rules (context and delegation, findings, task artifact,
  naming).
- VSCodium formats shell with shfmt and SQL with SQLTools, and reads
  `.editorconfig` (EditorConfig extension).
- A README pair in each numbered folder: what each file is, where it is
  linked, how to reload it and what not to touch. The root README links them
  and adds a diagram of the setup, a reload table and how to keep another PC
  up to date.
- `bootstrap.sh` stops before changing anything on an architecture other
  than x86_64, since Neovim and oh-my-posh are pinned to x86_64 builds.

### Changed

- Code comments, script output, CI step and test names and commit messages
  are now English, following the new `docs/contributing/comments.md`; the
  text the desktop shows stays Spanish. `.claude/comments.json` tells the
  shared check which files it cannot classify alone, and `tools/check.sh`
  fails on a Spanish comment. `install.sh --check` labels the links `ok`,
  `MISSING`, `STALE` and `FOREIGN`.
- `docs/getting-started` opens with a diagram of the steps, runs
  `bootstrap.sh --dry-run` before installing and `install.sh --check` at the
  end, and covers Parrot without VMware.
- `docs/keys-and-secrets` follows the Windows signing guide (new key or added
  UID, upload, verify, cache, backup) and explains how to verify commits signed
  on another machine.
- polybar: `launch.sh` closes the bars over IPC (`polybar-msg cmd quit`,
  `enable-ipc` on every bar) instead of `killall`, and waits at most 5 s: a
  bar without IPC left over from an older config stops it with a warning
  rather than duplicating the bars.
- CI step names and comments in English; the dotfiles-windows checkout moves
  to the commit whose docs checker also validates HTML `href`, `src` and
  `srcset`.
- The configs live in numbered layers, as in dotfiles-windows: `10-shell`,
  `15-git`, `20-terminal`, `25-desktop`, `30-editor`, `40-format`, `60-apps`
  and `70-system`. `install.sh` (or the `post-merge` hook) relinks the old
  paths without backups. The apt list moves from `bootstrap.sh` to
  `60-apps/apt.txt`.
- The Claude Code layer comes from `50-claude/` of the dotfiles-windows clone
  (`links.json`), and `install.sh` merges `~/.claude/settings.json` with its
  `install-settings.mjs` instead of copying a template.
- `tools/check.sh` checks the bilingual docs with `check-docs.mjs` from
  dotfiles-windows, which the CI checks out at a pinned commit.
- Prompt: the window title shows `~` in the home folder instead of its name,
  so the tab title does not reveal the real user name. Same as in
  dotfiles-windows.
- Global Prettier style: `*.jsonc` files are formatted without a trailing
  comma (`trailingComma: "none"`), because several tools do not accept it in
  JSONC. Same as in dotfiles-windows.
- `docs/` guides with English names (`getting-started`, `customization`,
  `anonymity`, `keys-and-secrets`) and code examples with English
  placeholders (`<your-noreply>`, `<user>`), the same in both languages.
- Same as on Windows: kitty at 12 pt (like PowerShell in Windows Terminal),
  the numeric keypad `Ctrl+/` shortcut to comment blocks in VSCodium
  (`vscodium/keybindings.json`) and Monokai Night's git colors in the
  explorer. VSCodium code in SemiBold: Linux draws a thinner stroke.
- zsh like PowerShell on Windows: quoted text in cyan and selection with a
  light background. `Ctrl+Shift+←/→` selects words in the VSCodium terminal
  too.
- polybar: colors with meaning (gray = off, color = active) from a single
  palette, `scripts/.config/scripts/palette.sh`.
- polybar: text in CaskaydiaCove SemiBold 12 pt, the same family as kitty,
  dunst and rofi.
- polybar: bars with widths fitted to their content and 12 px of spacing
  between them and from the edges, aligned with bspwm's `window_gap`.
- polybar: workspaces with a clear hierarchy (active `●` in orange, with
  windows in the text color, empty ones dimmed).
- Subtler corner radii: windows 10 px (was 20), bars, notifications and rofi
  8 px.
- 1 px `#555555` border on the focused window and on the bars.
- rofi: `monokai-soda` theme with the desktop palette; `Super+D` opens
  applications with icons (`Ctrl+Tab` switches to executables mode).
- Screen lock (`Super+Shift+X`) with `dm-tool lock`: LightDM's login screen,
  instant and with no extra packages.
- New 4K wallpaper (almost black, soft gradient), shared by the desktop and
  the login/lock screen (`system/setup.sh`, step 9).
- Anonymity with a ghost icon (green on, gray off), now next to the Firefox
  launchers.

### Fixed

- `install.sh` and `uninstall.sh` took any link starting with the repo path
  as their own (also `~/dotfiles-windows`), did not redo links to old repo
  paths, and lost the original if `ln` failed after the backup.
- Boot without errors: `system/setup.sh` (step 10) disables the pentest
  services that Parrot enables without a configuration (`hostapd-wpe`,
  `isc-dhcp-server`, `sslh`, `cpupower-gui`), which failed on every boot.
- `system/README`: the verification block had a `#` comment that zsh rejects
  when pasted (without `interactivecomments`).
- Claude Code hook: it blocked `$(cmd 2>/dev/null)` because it took the `)`
  as part of the redirection target.
- The anonymity toggle decided the state by whether a `tor` process existed:
  with the Tor that Parrot leaves running after boot, it believed anonymity
  was on and failed to turn it off. It now uses AnonSurf's state
  (`anonsurfd`).

### Removed

- `claude/` and `tools/check-docs.py`: the copy of the Claude Code layer and
  its checks now live only in dotfiles-windows.
- Iosevka: no configuration uses it anymore and `bootstrap.sh` no longer
  downloads it.
- i3lock-fancy and imagemagick: replaced by `dm-tool lock`.
- 26 unused third-party rofi themes, shipped without their license: only
  `monokai-soda` stays, and rofi's own themes in `/usr/share/rofi/themes/` load
  by name.

## [1.0.0] - 2026-09-30

First published version.

### Installation

- `bootstrap.sh`: full install in one command, idempotent, with downloads at
  pinned versions verified by SHA-256. It only installs what is missing and
  prints a short output in Spanish.
- `install.sh`: config links from any folder, backing up what already exists
  (without overwriting previous backups).
- `system/setup.sh`: system hardening, idempotent.
- Nerd Fonts (Iosevka, Hack, CaskaydiaCove) installed by the bootstrap; the
  repo includes no font binaries.

### Environment

- bspwm, sxhkd, polybar, picom (`glx` backend), rofi, kitty, dunst and zsh
  with the Monokai Soda palette; Neovim with NvChad and Lua and bash LSP.
- oh-my-posh prompt with the capr4n theme, shared with dotfiles-windows.
- zsh starts in about 70 ms: nvm loads the first time it is used.
- us/latam XKB keymap with a Caps Lock that turns off on press.
- Text selection with `Shift+Arrows` in zsh.
- Ethernet and VPN bars that detect the interface on their own (WireGuard
  included).

### Pentesting and privacy

- Active target in polybar with `settarget` (validates the IPv4) and
  `cleartarget`.
- Anonymity through Tor (`Super+A`) with an IPv6 and ICMP kill switch and
  exit verification.
- Personal and pentest Firefox profiles; the pentest one without target leaks
  to third parties or unrequested traffic (Firefox ESR 140).
- GPG agent configuration, commit signing and a `pass` guide.
- Folder shared with the host in VMware.

### Security

- Sudoers rule limited to exact commands (never `iptables` directly) and
  validated before it is installed.
- ufw firewall with incoming traffic blocked except loopback and VPN, on IPv4
  and IPv6.
- Automatic security patches (kernel and Tor included).
- Repair of `/etc/profile` if its `PATH` includes the current directory.
- Removal of the `docker` group (equivalent to root) if Docker is not
  installed.

### Quality

- CI on GitHub Actions and `tools/check.sh`: syntax, shellcheck, shfmt
  formatting, Lua, JSON, sudoers, XKB, public repo hygiene and gitleaks over
  the whole history.
- Documentation in `docs/` and rules for Claude Code in `.claude/rules/`.

[Unreleased]: https://github.com/M1gu3l4ngel/dotfiles-parrot/compare/v2.1.0...HEAD
[2.1.0]: https://github.com/M1gu3l4ngel/dotfiles-parrot/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/M1gu3l4ngel/dotfiles-parrot/compare/v1.0.0...v2.0.0
[1.0.0]: https://github.com/M1gu3l4ngel/dotfiles-parrot/releases/tag/v1.0.0
