#!/usr/bin/env bash
set -euo pipefail

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_SCRIPT_PATH="${CURRENT_DIR}/tmux/scripts/pi-sessionizer"

KEY_OPTION='@pi-sessionizer-key'
BOUND_KEY_OPTION='@pi-sessionizer-bound-key'
ENABLE_BINDING_OPTION='@pi-sessionizer-enable-binding'
ENABLE_HOOKS_OPTION='@pi-sessionizer-enable-hooks'
POPUP_WIDTH_OPTION='@pi-sessionizer-popup-width'
POPUP_HEIGHT_OPTION='@pi-sessionizer-popup-height'
SCRIPT_OPTION='@pi-sessionizer-script'

AFTER_SELECT_PANE_INDEX=530
AFTER_SELECT_WINDOW_INDEX=531
CLIENT_ATTACHED_INDEX=532
PANE_FOCUS_OUT_INDEX=533

get_tmux_option() {
  local option=$1
  local default_value=$2
  local value

  value="$(tmux show-option -gqv "$option" 2>/dev/null || true)"
  if [[ -n $value ]]; then
    printf '%s\n' "$value"
    return 0
  fi

  printf '%s\n' "$default_value"
}

is_enabled() {
  case "${1,,}" in
    1|on|yes|true)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

shell_quote() {
  local value=$1

  printf "'%s'" "${value//\'/\'\\\'\'}"
}

build_hook_command() {
  local hook_name=$1
  local index=$2
  local script_path=$3
  shift 3

  local script_quoted hook_quoted arg

  script_quoted=$(shell_quote "$script_path")
  hook_quoted=$(shell_quote "${hook_name}[${index}]")

  printf 'run-shell -b "if [ -x %s ]; then %s' "$script_quoted" "$script_quoted"
  for arg in "$@"; do
    printf ' %s' "$(shell_quote "$arg")"
  done
  printf '; else tmux set-hook -gu %s >/dev/null 2>&1 || true; fi"' "$hook_quoted"
}

build_binding_command() {
  local key=$1
  local popup_width=$2
  local popup_height=$3
  local script_path=$4
  local script_quoted key_quoted popup_width_quoted popup_height_quoted bound_key_option_quoted

  script_quoted=$(shell_quote "$script_path")
  key_quoted=$(shell_quote "$key")
  popup_width_quoted=$(shell_quote "$popup_width")
  popup_height_quoted=$(shell_quote "$popup_height")
  bound_key_option_quoted=$(shell_quote "$BOUND_KEY_OPTION")

  printf 'if [ -x %s ]; then tmux display-popup -w %s -h %s -E %s; else tmux unbind-key %s >/dev/null 2>&1 || true; tmux set-option -gu %s >/dev/null 2>&1 || true; fi' \
    "$script_quoted" \
    "$popup_width_quoted" \
    "$popup_height_quoted" \
    "$script_quoted" \
    "$key_quoted" \
    "$bound_key_option_quoted"
}

set_plugin_defaults() {
  tmux set-option -goq "$KEY_OPTION" 'C-k'
  tmux set-option -goq "$ENABLE_BINDING_OPTION" 'on'
  tmux set-option -goq "$ENABLE_HOOKS_OPTION" 'on'
  tmux set-option -goq "$POPUP_WIDTH_OPTION" '90%'
  tmux set-option -goq "$POPUP_HEIGHT_OPTION" '85%'
  tmux set-option -goq "$SCRIPT_OPTION" "$DEFAULT_SCRIPT_PATH"
}

bind_picker_key() {
  local enabled key previous_key popup_width popup_height script_path

  enabled="$(get_tmux_option "$ENABLE_BINDING_OPTION" 'on')"
  key="$(get_tmux_option "$KEY_OPTION" 'C-k')"
  previous_key="$(tmux show-option -gqv "$BOUND_KEY_OPTION" 2>/dev/null || true)"
  popup_width="$(get_tmux_option "$POPUP_WIDTH_OPTION" '90%')"
  popup_height="$(get_tmux_option "$POPUP_HEIGHT_OPTION" '85%')"
  script_path="$(get_tmux_option "$SCRIPT_OPTION" "$DEFAULT_SCRIPT_PATH")"

  if [[ -n $previous_key && $previous_key != "$key" ]]; then
    tmux unbind-key "$previous_key" >/dev/null 2>&1 || true
  fi

  if is_enabled "$enabled"; then
    tmux bind-key "$key" run-shell -b "$(build_binding_command "$key" "$popup_width" "$popup_height" "$script_path")"
    tmux set-option -gq "$BOUND_KEY_OPTION" "$key"
    return 0
  fi

  if [[ -n $previous_key ]]; then
    tmux unbind-key "$previous_key" >/dev/null 2>&1 || true
  fi
  tmux set-option -gu "$BOUND_KEY_OPTION" >/dev/null 2>&1 || true
}

set_hook_at() {
  local hook_name=$1
  local index=$2
  local command=$3

  tmux set-hook -g "${hook_name}[${index}]" "$command"
}

unset_hook_at() {
  local hook_name=$1
  local index=$2

  tmux set-hook -gu "${hook_name}[${index}]" >/dev/null 2>&1 || true
}

configure_hooks() {
  local enabled script_path

  enabled="$(get_tmux_option "$ENABLE_HOOKS_OPTION" 'on')"
  script_path="$(get_tmux_option "$SCRIPT_OPTION" "$DEFAULT_SCRIPT_PATH")"

  if is_enabled "$enabled"; then
    set_hook_at 'after-select-pane' "$AFTER_SELECT_PANE_INDEX" "$(build_hook_command 'after-select-pane' "$AFTER_SELECT_PANE_INDEX" "$script_path" '--mark-seen-current-no-visit')"
    set_hook_at 'after-select-window' "$AFTER_SELECT_WINDOW_INDEX" "$(build_hook_command 'after-select-window' "$AFTER_SELECT_WINDOW_INDEX" "$script_path" '--mark-seen-current-no-visit')"
    set_hook_at 'client-attached' "$CLIENT_ATTACHED_INDEX" "$(build_hook_command 'client-attached' "$CLIENT_ATTACHED_INDEX" "$script_path" '--mark-seen-current-no-visit')"
    set_hook_at 'pane-focus-out' "$PANE_FOCUS_OUT_INDEX" "$(build_hook_command 'pane-focus-out' "$PANE_FOCUS_OUT_INDEX" "$script_path" '--mark-seen' '#{hook_pane}')"
    return 0
  fi

  unset_hook_at 'after-select-pane' "$AFTER_SELECT_PANE_INDEX"
  unset_hook_at 'after-select-window' "$AFTER_SELECT_WINDOW_INDEX"
  unset_hook_at 'client-attached' "$CLIENT_ATTACHED_INDEX"
  unset_hook_at 'pane-focus-out' "$PANE_FOCUS_OUT_INDEX"
}

main() {
  set_plugin_defaults
  bind_picker_key
  configure_hooks
}

main "$@"
