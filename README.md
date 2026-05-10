# pi-sessionizer

Small tmux + pi setup for tracking active pi panes, jumping between them, and auto-naming sessions.

`pi-sessionizer` is split across two install paths that are meant to be used together:

- the **pi package** installs the pi extensions
- the **TPM plugin** installs the tmux keybinding and hooks

Using both is expected and does not create conflicting config.

## What is included

- `pi-sessionizer.tmux` — TPM entrypoint for tmux keybindings and hooks
- `tmux/scripts/pi-sessionizer` — picker for active pi panes
- `pi/extensions/agent-state` — writes tmux pane metadata for pi sessions
- `pi/extensions/auto-rename` — auto-names sessions and tmux pane titles

## Prerequisites

- [pi](https://pi.dev)
- `tmux` 3.2 or newer (for `display-popup`)
- `fzf`
- [TPM](https://github.com/tmux-plugins/tpm) if you want TPM-managed tmux install

## Install the pi package

Install the pi extensions from git:

```bash
pi install git:github.com/joshchart/pi-sessionizer
```

For a local checkout while developing:

```bash
pi install /absolute/path/to/pi-sessionizer
```

This installs only the pi extensions. For the tmux integration, also install the TPM plugin below.

## Install the TPM plugin

Add this to `tmux.conf`:

```tmux
set -g @plugin 'joshchart/pi-sessionizer'
```

Optional overrides:

```tmux
set -g @pi-sessionizer-key 'C-k'
set -g @pi-sessionizer-popup-width '90%'
set -g @pi-sessionizer-popup-height '85%'
set -g @pi-sessionizer-enable-binding 'on'
set -g @pi-sessionizer-enable-hooks 'on'
```

Then reload tmux and install plugins with TPM.

The TPM plugin automatically:

- binds `C-k` to open the picker
- registers the pane/window/client hooks used to track seen completions
- points those hooks at `tmux/scripts/pi-sessionizer`

## Manual install fallback

If you do not want TPM, clone the repo and wire tmux to the root plugin file directly.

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

### TPM

Remove this line from `tmux.conf`:

```tmux
set -g @plugin 'joshchart/pi-sessionizer'
```

Then clean the plugin from your TPM plugins directory, and reload tmux.

### Manual install

Remove the `run-shell` line that points at `pi-sessionizer.tmux`, run the matching `pi remove ...` command, and reload tmux.

## Updating

- pi package: run `pi update` or reinstall from the same source
- TPM: update through TPM as you do for other plugins
- local checkout: pull the repo and reload tmux if needed

## Credits

Inspired by:

- https://github.com/theprimeagen/tmux-sessionizer
- https://github.com/jrmoulton/tmux-sessionizer
