# pi-sessionizer

Small tmux + pi setup for tracking active pi panes, jumping between them, and auto-naming sessions.

`pi-sessionizer` is run from a single pi-managed checkout:

- `pi install` installs the pi extensions from this repo
- tmux sources `pi-sessionizer.tmux` from that same checkout with `run-shell`

That means `pi update` updates the same files used by both pi and tmux.

## What is included

- `pi-sessionizer.tmux` — tmux entrypoint for keybindings and hooks
- `tmux/scripts/pi-sessionizer` — picker for active pi panes
- `pi/extensions/agent-state` — writes tmux pane metadata for pi sessions
- `pi/extensions/auto-rename` — auto-names sessions and tmux pane titles

## Prerequisites

- [pi](https://pi.dev)
- `tmux` 3.2 or newer (for `display-popup`)
- `fzf`

## Install the pi package

Install the pi extensions from git:

```bash
pi install git:github.com/joshchart/pi-sessionizer
```

For a local checkout while developing:

```bash
pi install /absolute/path/to/pi-sessionizer
```

For the tmux integration, source the pi-managed checkout directly with `run-shell`.

## Install the tmux integration

### Option 1: Source the pi-managed checkout directly

If you installed the package from git with pi:

```bash
pi install git:github.com/joshchart/pi-sessionizer
```

then you can have tmux source the same checkout that `pi install` and `pi update` manage:

```tmux
run-shell '~/.pi/agent/git/github.com/joshchart/pi-sessionizer/pi-sessionizer.tmux'
```

`pi update` updates the same checkout tmux is using. Reload tmux after updating, for example:

```bash
tmux source-file ~/.config/tmux/tmux.conf
```

If you use `~/.tmux.conf`, reload that file instead.

Optional overrides:

```tmux
set -g @pi-sessionizer-key 'C-k'
set -g @pi-sessionizer-popup-width '90%'
set -g @pi-sessionizer-popup-height '85%'
set -g @pi-sessionizer-enable-binding 'on'
set -g @pi-sessionizer-enable-hooks 'on'
```

`pi-sessionizer.tmux` automatically:

- binds `C-k` to open the picker
- registers the pane/window/client hooks used to track seen completions
- points those hooks at `tmux/scripts/pi-sessionizer`

### Option 2: Manual local checkout

If you prefer a local development checkout, clone the repo and wire tmux to the root plugin file directly.

```bash
git clone https://github.com/joshchart/pi-sessionizer.git ~/workspaces/pi-sessionizer
pi install ~/workspaces/pi-sessionizer
```

Then add this to `tmux.conf`:

```tmux
run-shell '~/workspaces/pi-sessionizer/pi-sessionizer.tmux'
```

Reload tmux after editing, for example:

```bash
tmux source-file ~/.config/tmux/tmux.conf
```

If you use `~/.tmux.conf`, reload that file instead.

## Uninstall

### pi package

If you installed from git:

```bash
pi remove git:github.com/joshchart/pi-sessionizer
```

If you installed from a local checkout:

```bash
pi remove /absolute/path/to/pi-sessionizer
```

### pi-managed tmux integration

Remove this line from `tmux.conf`:

```tmux
run-shell '~/.pi/agent/git/github.com/joshchart/pi-sessionizer/pi-sessionizer.tmux'
```

Then run:

```bash
pi remove git:github.com/joshchart/pi-sessionizer
```

and reload tmux.

### Manual local checkout

Remove the `run-shell` line that points at your local checkout's `pi-sessionizer.tmux`, run the matching `pi remove ...` command, and reload tmux.

## Updating

- pi-managed tmux integration: run `pi update`, then reload tmux config
- local checkout: pull the repo and reload tmux if needed

## Credits

Inspired by:

- https://github.com/theprimeagen/tmux-sessionizer
- https://github.com/jrmoulton/tmux-sessionizer
