# dotfiles

My new, simplified, dotfiles

## Installation

1. Install Mac package manager: [`brew`](http://brew.sh)

   ```shell
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

1. Install the terminal: [`kitty`](https://sw.kovidgoyal.net/kitty)

   ```shell
   brew install kitty
   ```

1. You need to `make` `less` `git`! `unzip` your `gcc`, `catimg` `jq`
   `git-lfs`, plus `autoconf` (`build-fzf-tab-module` needs it):

   ```shell
   brew install make less git unzip gcc jq catimg git-lfs autoconf
   ```

1. Install GNU scripts, for better general tools:
   [`coreutils`](https://www.gnu.org/software/coreutils/)

   ```shell
   brew install coreutils
   ```

1. Install a better git diff tool: [`git-delta`](diff-so-fancy)

   ```shell
   brew install git-delta
   ```

1. Install the universal file converter: [`pandoc`](https://pandoc.org)

   ```shell
   brew install pandoc
   ```

1. Install the prompt: [`starship`](https://starship.rs/)

   ```shell
   brew install starship
   ```

1. Install the fuzzy-finder: [`fzf`](https://github.com/junegunn/fzf)

   ```shell
   brew install fzf
   ```

1. Install the smarter cd command:
   [`zoxide`](https://github.com/ajeetdsouza/zoxide)

   ```shell
   brew install zoxide
   ```

1. Install the modern replace for ls:
   [`eza`](https://github.com/eza-community/eza)

   ```shell
   brew install eza
   ```

1. Install the cat replacement (with wings):
   [`bat`](https://github.com/sharkdp/bat)

   ```shell
   brew install bat
   ```

1. Install the corn for basic shell commands (the output colorizer):
   [`grc`][grc]

   ```shell
   brew install grc
   ```

1. Install file colors config generator:
   [`vivid`](https://github.com/sharkdp/vivid)

   ```shell
   brew install vivid
   ```

1. Install shell syntax highlightning:
   [`fast-syntax-highlighting`][fast-syntax-highlighting]

   ```shell
   git clone https://github.com/zdharma-continuum/fast-syntax-highlighting ~/.fsyh
   ```

1. Install base completions:
   [`zsh-completions`](https://github.com/zsh-users/zsh-completions)

   ```shell
   brew install zsh-completions
   ```

   If every new shell then asks `zsh compinit: insecure directories`, drop
   group and world write access from the folders it flags:

   ```shell
   compaudit | xargs chmod go-w
   ```

1. Install suggestions as you type:
   [`zsh-autosuggestions][zsh-autosuggestions`]

   ```shell
   brew install zsh-autosuggestions
   ```

1. Install a better completion UI:
   [`fzf-tab`](https://github.com/Aloxaf/fzf-tab)

   ```shell
   git clone https://github.com/Aloxaf/fzf-tab ~/.fzf-tab
   ```

1. Install some premade configs for fzf-tab: [`fzf-tab-source`][fzf-tab-source]

   ```shell
   git clone https://github.com/Freed-Wu/fzf-tab-source ~/.fzf-tab-source
   ```

1. Install the lord of terminal multiplexers:
   [`tmux`](https://github.com/tmux/tmux)

   ```shell
   brew install tmux
   ```

1. Install its package manager: [`tpm`](https://github.com/tmux-plugins/tpm)

   ```shell
   git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
   ```

1. Install the searcher: [`ripgrep`](https://github.com/BurntSushi/ripgrep)

   ```shell
   brew install ripgrep
   ```

1. Install the per folder `.env` file loader: [`direnv`](https://direnv.net/)

   ```shell
   brew install direnv
   ```

1. Install "FiraCode Nerd Font Mono" ([Nerd Fonts](https://www.nerdfonts.com/)
   — the cask ships the Mono variant too):

   ```shell
   brew install --cask font-fira-code-nerd-font
   ```

1. Install the runtime version manager: [`mise`](https://mise.jdx.dev)

   ```shell
   brew install mise
   ```

1. Install runtimes for `elixir`, `erlang`, `rust`, `python`, `node`, `yarn`,
   `just` and `zig`:

   ```shell
   mise use -g elixir@latest
   mise use -g erlang@latest
   mise use -g rust@latest
   mise use -g python@latest
   mise use -g node@latest
   mise use -g yarn@latest
   mise use -g just@latest
   mise use -g zig@latest
   ```

1. Install the way to load project sessions into tmux:
   [`tmux-sessionizer`][tmux-sessionizer]. `cargo` comes from the Rust that
   mise just installed, and the shell only puts it on `PATH` after
   `make install`, so run it through mise:

   ```shell
   mise exec rust -- cargo install tmux-sessionizer
   ```

1. Install [`neovim`](https://neovim.io)

   ```shell
   brew install neovim
   ```

1. Install [`nvim_url`](https://github.com/kelvinst/nvim_url):

   ```shell
   git clone https://github.com/kelvinst/nvim_url.git ~/.nvim_url
   make -C ~/.nvim_url install
   ```

1. Install the tools the neovim plugins shell out to: the Lua formatter
   [`stylua`](https://github.com/JohnnyMorganz/StyLua) (`conform.nvim`), the
   GitHub CLI [`gh`](https://cli.github.com) (`octo.nvim`) and the issue
   tracker [`bd`](https://github.com/steveyegge/beads) (`nvim-beads`, and the
   tracker this repo uses). Markdown formats with `prettier`, `lua_ls` comes
   from Mason on first start, and image previews use `catimg` — all covered by
   other steps:

   ```shell
   brew install stylua gh beads
   gh auth login
   ```

   Copilot runs on the `node` mise installs; sign it in from inside neovim with
   `:Copilot auth`.

1. Install the tiling window manager:
   [AeroSpace](https://github.com/nikitabobko/AeroSpace)

   ```shell
   brew install --cask nikitabobko/tap/aerospace
   ```

   It needs Accessibility permission (System Settings → Privacy & Security →
   Accessibility).

1. Install [skhd](https://github.com/asmvik/skhd)

   ```shell
   brew install asmvik/formulae/skhd
   ```

1. Install [JankyBorders](https://github.com/FelixKratz/JankyBorders)

   ```shell
   brew tap felixkratz/formulae
   brew trust felixkratz/formulae
   brew install felixkratz/formulae/borders
   ```

   `brew trust` is required, or brew refuses to load the formula. `borders`
   only starts when AeroSpace launches (`after-startup-command` in
   `aerospace.toml`, with its colors and width), so on first install restart
   AeroSpace.

1. Let cmd+ctrl+drag move a window from anywhere in it:

   ```shell
   defaults write -g NSWindowShouldDragOnGesture -bool true
   ```

   It takes effect after a logout/login (or restarting the app). AeroSpace
   still snaps tiled windows back into the layout, so only floating windows
   move freely.

1. Install the sandbox the `cl` and `cx` aliases run Claude Code and Codex in:
   [ai-jail](https://github.com/akitaonrails/ai-jail). `make install` copies
   its config (`ai-jail` → `~/.ai-jail`):

   ```shell
   brew tap akitaonrails/tap && brew install ai-jail
   ```

1. Install the worktree manager:
   [`worktrunk`](https://github.com/0k-software/worktrunk)

   ```shell
   brew install worktrunk
   ```

1. Install the secret scanner the pre-commit hook runs:
   [`gitleaks`](https://github.com/gitleaks/gitleaks)

   ```shell
   brew install gitleaks
   ```

1. Install the code formatter: [`prettier`](https://prettier.io)

   ```shell
   mise exec node -- npm install -g prettier
   ```

1. Install [claude code](https://claude.com/product/claude-code)

   ```shell
   curl -fsSL https://claude.ai/install.sh | bash
   ```

1. Install [claude code acp](https://github.com/zed-industries/claude-code-acp)

   ```shell
   mise exec node -- npm install -g @zed-industries/claude-code-acp
   ```

1. Install [Hammerspoon](https://www.hammerspoon.org)

   ```shell
   brew install --cask hammerspoon
   ```

1. Turn on System Settings → Notifications → "Allow notifications when
   mirroring or sharing the display". `bin/kvm` (next step) mirrors the
   built-in onto the Dell, and while a display is mirrored macOS keeps every
   notification off the screen — so `hammerspoon/nag.lua`, which beeps for
   notifications it sees on screen, stays silent too. cmd-ctrl-g
   (`hammerspoon/notifyclick.lua`) opens the first notification on screen,
   expanding a stack first.

1. Set up `bin/kvm`, which hands the Dell between this Mac and the work Mac on
   its KVM (cmd-shift-d in `aerospace.toml`). `m1ddc` switches the monitor's
   input; `displayplacer` mirrors the built-in onto the Dell while the other
   Mac has it, so Universal Control never routes through a Dell nobody can see.
   After `make install`, start the watcher with this Mac's input (USB-C, 27)
   and the other's (HDMI 1, 17):

   ```shell
   brew install m1ddc displayplacer
   kvm agent install 27 17
   ```

   The work Mac needs only `bin/kvm`, the same two brew packages and
   `kvm agent install 17 27`. Its watcher does its half whenever the input
   changes, from cmd-shift-d here or the Dell's own button.

   cmd-ctrl-d (`kvm arrange`) opens Arrange Displays to place the other Mac:
   macOS keeps a single link between the two Macs, so a placement right for one
   KVM state is off for the other. It presses Arrange through Hammerspoon's
   `hs`, which needs the Hammerspoon step above. alt-cmd-d (`kvm relink`) links
   keyboard and mouse to the other Mac again, through the Displays pane's +
   menu.

   alt-cmd-d is also macOS's "Turn Dock hiding on/off" shortcut (symbolic
   hotkey 52). Turn that one off so only AeroSpace sees the key, then apply it
   without logging out:

   ```shell
   defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 52 \
     '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>100</integer><integer>2</integer><integer>1572864</integer></array><key>type</key><string>standard</string></dict></dict>'
   /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
   ```

1. Install [Katapult](https://github.com/kelvinst/katapult): its
   `make install` puts `katapult` in `~/.local/bin`. `hammerspoon/init.lua`
   loads `katapult-spoon.lua` straight from the `~/Developer/katapult` checkout
   to open Katapult links without loading the page (see the step on the default
   browser below).

   ```shell
   git clone https://github.com/kelvinst/katapult.git ~/Developer/katapult
   make -C ~/Developer/katapult install
   ```

1. Clone this repo and run `make` to install:

   ```shell
   git clone https://github.com/kelvinst/dotfiles.git ~/Developer/dotfiles
   make -C ~/Developer/dotfiles install
   ```

1. Put your git identity in `~/.gitconfig.local`. The repo's `gitconfig` leaves
   out your name and email and includes that file, which stays on this machine
   and out of the repo:

   ```shell
   git config --file ~/.gitconfig.local user.name "Your Name"
   git config --file ~/.gitconfig.local user.email "you@example.com"
   ```

   Always pass `--file ~/.gitconfig.local`, never `--global`, even when git's
   own error message suggests it: `--global` writes to `~/.gitconfig`, which
   `make update` copies back into the repo.

1. Install the fzf-tab binary module to speed up coloring: ([for
   reference][fzf-tab-bin-module]). `build-fzf-tab-module` lives in this repo's
   `bin/`, so it is only on `PATH` after `make install`:

   ```shell
   build-fzf-tab-module
   ```

1. Install the `hs` command-line tool, so Hammerspoon can be driven from a
   shell instead of its GUI console. It is a symlink into the app bundle — the
   same one `hs.ipc.cliInstall()` would make from the console, just pointed at
   `~/.local/bin` (already on `PATH`) so no `sudo` is needed:

   ```shell
   ln -sf /Applications/Hammerspoon.app/Contents/Frameworks/hs/hs ~/.local/bin/hs
   ```

   It only answers once Hammerspoon is running a config that does
   `require("hs.ipc")` — `hammerspoon/init.lua` here does. Restart Hammerspoon
   after `make install` to pick that up, then check it:

   ```shell
   killall Hammerspoon; open -a Hammerspoon; sleep 2; hs -c 'hs.processInfo.version'
   ```

1. Make Hammerspoon the default browser, so links open in the Chrome window on
   the _focused_ aerospace workspace instead of wherever Chrome last had focus,
   and Katapult links open their app without a browser tab. macOS will ask for
   confirmation:

   ```shell
   hs -c 'hs.urlevent.setDefaultHandler("http")'
   ```

   The one call covers `https` too — Hammerspoon changes both schemes together,
   so a second command for `https` would only prompt you again for a change
   already made.

   This routes every app's links through Hammerspoon, not just one. Undo it in
   System Settings → Desktop & Dock → Default web browser.

1. Free ⌥F3 for the window hints. `alt-f3` drops a letter on every window of
   the visible aerospace workspaces, on both monitors (accordion stacks flip to
   tiles while the overlay is up); type a letter to focus that window, or Esc
   to back out. macOS binds ⌥F3 to Mission Control by default and swallows it
   before Hammerspoon sees it, so turn that shortcut off (or move it off ⌥F3)
   in System Settings → Keyboard → Keyboard Shortcuts → Mission Control. Plain
   F3 stays free for Homerow. Hammerspoon also needs Accessibility permission
   (System Settings → Privacy & Security → Accessibility).

1. Check the keyboard remaps, which need nothing installed beyond Hammerspoon
   (no driver, no admin), so they work on a managed Mac too:

   - **Caps Lock is Control**, on every keyboard. `make install` loads a
     LaunchAgent (`launchagents/com.kelvinst.caps-to-control.plist`) that runs
     `hidutil` now and at each login. Leave Caps Lock unmapped in System
     Settings → Keyboard → Keyboard Shortcuts → Modifier Keys. To apply it by
     hand, or check it took:

     ```shell
     hidutil property --set '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x7000000E0}]}'
     hidutil property --get UserKeyMapping
     ```

   - **Double-tap a left modifier** for the ErgoDox right-thumb keys
     (`hammerspoon/doubletap.lua`): Control (and so Caps Lock) → Return,
     Command → Space, Option → Backspace, as one keystroke with no repeat. Hold
     Shift while double-tapping Control for Shift+Return. Tap, then press and
     hold for half a second, and it sends the modifier with the key instead:
     Ctrl+Return, Cmd+Space, Option+Backspace. The catch: a quick tap followed
     by a slow chord (tap Command, then hold it and pause before Tab) fires the
     hold first. It rides on the Accessibility permission above; password
     fields block it, like any eventtap.

Feel free to fork and clone it from there. This is under MIT license, do what
you want, just give me some credit for it. 😁

## Optional

Extras that are not needed on every machine. Skip any of these.

1. Install the VPN mesh: [Tailscale](https://tailscale.com)

   ```shell
   brew install --cask tailscale-app
   ```

   Then turn on Settings → CLI integration in the menu bar app, which puts the
   `tailscale` command in `/usr/local/bin` (already on `PATH`).

1. Share kix's pages (like the preflight diff) with your other devices over
   Tailscale. This serves `~/Shared` on the tailnet only and writes its URL
   into kix's config, built from this machine's name so it never lands in this
   repo:

   ```shell
   mkdir -p ~/Shared ~/.config/kix
   tailscale serve --bg --set-path /shared ~/Shared
   printf 'KIX_SHARE_DIR=%s\nKIX_SHARE_URL=https://%s/shared\n' ~/Shared \
     "$(tailscale status --json | jq -r '.Self.DNSName | rtrimstr(".")')" \
     > ~/.config/kix/config
   ```

## FAQ

- How to uninstall?
  - Just `make clean`, that's it
- I changed the files in here, how to reinstall?
  - Just run `make`, it will clean the files in your home and copy them again
- I changed the files in my home dir, how do I copy them here?
  - Just run `make update`, and we will copy your config files back in here

[zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
[tmux-sessionizer](https://github.com/jrmoulton/tmux-sessionizer)
[fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)
[fzf-tab-source](https://github.com/Freed-Wu/fzf-tab-source)
[fzf-tab-bin-module](https://github.com/Aloxaf/fzf-tab?tab=readme-ov-file#binary-module)
[grc](https://github.com/garabik/grc)
