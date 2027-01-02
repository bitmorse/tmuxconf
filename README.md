# tmuxconf

My tmux setup: tappable window tabs, touch scrolling, a link picker, a cheatsheet and a
window overview.
It works well from phone SSH apps such as ServerCat.

## Install on a new server

```sh
git clone https://github.com/bitmorse/tmuxconf.git ~/tmuxconf
cd ~/tmuxconf
make install
```

## Update

```sh
cd ~/tmuxconf && make update     # git pull + re-link + reload tmux
```

## How it works

`make install` creates symlinks that point into this repo, so a `git pull` changes the
config on that server straight away:

| Link                    | Points to         |
|-------------------------|-------------------|
| `~/.tmux.conf`          | `tmux.conf`       |
| `~/.tmux/tmuxconf`      | this repo         |
| `~/.local/bin/tmux-help`| `bin/tmux-help`   |
| `~/.local/bin/img-test` | `bin/img-test`    |

If a real file is already in one of those places, it is renamed to `*.bak.<timestamp>` first.
An old `~/.config/tmux/tmux.conf` is renamed the same way, because tmux would load it too.
`make uninstall` removes the links.

Features that need a newer tmux (image passthrough 3.3+, hyperlinks, sixel and the `+` button 3.4+)
are skipped quietly on older servers. Tested with tmux 3.0a, 3.2a, 3.3a, 3.4 and 3.5a;
before 3.2, the cheatsheet and link view open in a window instead of a popup. Run `make check` to see which features a server gets.

If a server's locale isn't UTF-8, tmux would show symbols as `_`. The config notices this when you
connect and reconnects you once with UTF-8 on (`tmux -u`).

## Per-server tweaks

Put them in `~/.tmux.local.conf`. It is loaded last and is not part of the repo.

## Layout

```
tmux.conf          the config
bin/               commands: tmux-help, img-test
scripts/           helpers called by tmux.conf (url-picker, close-picker, close-pane, version-ge, fix-cell-size)
share/             cheatsheet.txt (shown by Ctrl-b h)
```

## Keys

Press `Ctrl-b h` inside tmux to see them all. The added ones are:

- `Ctrl-b h`: cheatsheet
- `Ctrl-b u`: pick a link from the screen
- `Ctrl-b g`: overview of all windows, tap one to switch
- `Ctrl-b k`: close a window from a menu
- `Ctrl-b a`: copy everything on screen in this pane
- `Ctrl-b t`: switch tmux mouse mode off or on (some terminal apps need it off for their own selection)
- Tabs at the top: tap one to switch, tap `+` for a new window. The status bar stays at the bottom,
  and hides on screens under 20 rows (phone held sideways).
- `PgUp` / `PgDn`: previous or next tab, no `Ctrl-b` needed. Programs such as `less` no longer get
  these keys; scroll by swiping, or with `Ctrl-b PgUp`.
- `Option-d` (Alt-d): split side by side, no `Ctrl-b` needed.
- `Option-w` (Alt-w): close this pane, or the tab if it has only one. Asks first;
  Enter (tmux 3.2+) or `y` closes, `n` or Esc cancels.
  Programs no longer get these two keys.
- Windows running Claude Code show the Claude session title as their name.
- Drag to select: the selection is copied and stays highlighted (not in iTerm2, see below). Double-tap selects a word, triple-tap a line.

### Copying to your device's clipboard

Copied text always goes to the tmux buffer (`Ctrl-b ]` pastes it). It also reaches your
device's clipboard if the terminal app accepts OSC 52, as iTerm2 can.

In iTerm2, allow it under Settings > General > Selection > "Applications in terminal
may access clipboard". Then just drag to select: the text is copied when you let go, so
`Cmd-C` isn't needed, and `Cmd-V` pastes. The highlight disappears after copying, because
tmux ignores `Cmd-V` while it is showing. To select with iTerm2 itself and copy with
`Cmd-C`, hold Option while dragging.

ServerCat ignored OSC 52 when tested (January 2027). To copy to the phone there,
long-press to select and copy with ServerCat itself. This works with mouse mode on or off.
Wrapped lines are copied with their line breaks; for links, tap them or use `Ctrl-b u`.
