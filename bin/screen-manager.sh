#!/usr/bin/env bash

# JSON backend for Display Center. Hyprland remains the only source of truth.
set -euo pipefail

hyprctl_bin="${HYPRCTL_BIN:-hyprctl}"

json_error() {
  jq -cn --arg message "$1" '{status: "error", message: $message}'
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || json_error "Missing required command: $1"
}

monitor_json() {
  local output
  if ! output="$("$hyprctl_bin" -j monitors all 2>&1)"; then
    jq -cn --arg message "Hyprland is unavailable: ${output}" '{status: "error", message: $message}'
    return 1
  fi
  if ! jq -e . >/dev/null 2>&1 <<<"$output"; then
    jq -cn '{status: "error", message: "Hyprland returned invalid monitor data"}'
    return 1
  fi
  printf '%s\n' "$output"
}

is_safe_output_name() { [[ "$1" =~ ^[[:alnum:]_.:-]+$ ]]; }

normal_workspaces_lua() {
  local target="$1"
  cat <<EOF
for _, workspace in ipairs(hl.get_workspaces()) do
  if not workspace.special then
    hl.dispatch(hl.dsp.workspace.move({ workspace = workspace.id, monitor = "${target}" }))
  end
end
EOF
}

restore_wallpaper() {
  "$HOME/.local/bin/desktop-wallpaper-backend" restore >/dev/null || printf '%s\n' "Wallpaper restore failed" >&2
}

run_layout() {
  local profile="$1" target="$2" lua="$3" result
  if ! result="$("$hyprctl_bin" eval "$lua" 2>&1)"; then
    json_error "Could not apply ${profile}: ${result}"
  fi
  if [[ "$result" =~ (^|[[:space:]])error([[:space:]:]|$) ]]; then
    json_error "Could not apply ${profile}: ${result}"
  fi
  restore_wallpaper
  jq -cn --arg profile "$profile" --arg target "$target" '{status: "ok", profile: $profile, target: $target}'
}

status() {
  local monitors
  if ! monitors="$(monitor_json)"; then
    printf '%s\n' "$monitors"
    return 1
  fi
  jq -c '
    def kind:
      if (.name | test("^eDP-")) then "internal"
      elif (.name | test("^HEADLESS-")) then "virtual"
      else "external"
      end;
    [.[] | {name, kind: kind, active: (.disabled != true), focused: (.focused == true),
        description: (.description // "Display"), make: (.make // ""), model: (.model // ""),
        serial: (.serial // ""), width: (.width // 0), height: (.height // 0),
        refreshRate: (.refreshRate // 0), scale: (.scale // 1), x: (.x // 0), y: (.y // 0),
        mirrorOf: (.mirrorOf // ""), availableModes: (.availableModes // [])}] as $outputs
    | ($outputs | map(select(.kind == "internal")) | first) as $internal
    | ($outputs | map(select(.kind == "external" and .active))) as $externals
    | {
        status: "ok",
        monitors: $outputs,
        activeProfile: (
          if ($internal.active == true and ($externals | length) == 0) then "laptop"
          elif ($internal.active != true and ($externals | length) > 0) then "external"
          elif ($internal.active == true and any($externals[]; .mirrorOf == $internal.name)) then "mirror"
          elif ($internal.active == true and ($externals | length) > 0) then "extend"
          else "custom"
          end
        )
      }' <<<"$monitors"
}

apply() {
  local profile="${1:-}" requested_output="${2:-}" monitors internal external_names selected output disable_externals=""
  local external_mode="preferred" external_scale='"auto"'
  case "$profile" in laptop|external|extend|mirror) ;; *) json_error "Unknown display profile: ${profile:-none}" ;; esac

  if ! monitors="$(monitor_json)"; then
    printf '%s\n' "$monitors"
    return 1
  fi
  internal="$(jq -r '[.[] | select(.name | test("^eDP-")) | .name][0] // empty' <<<"$monitors")"
  [[ -n "$internal" ]] || json_error "No internal display was found"
  if [[ -n "$requested_output" ]] && ! is_safe_output_name "$requested_output"; then
    json_error "Invalid display name"
  fi

  external_names="$(jq -r '.[] | select((.name | test("^eDP-|^HEADLESS-")) | not) | .name' <<<"$monitors")"
  if [[ "$profile" == "laptop" ]]; then
    selected="$internal"
  else
    selected="$requested_output"
    [[ -n "$selected" ]] || selected="$(head -n1 <<<"$external_names")"
    [[ -n "$selected" ]] || json_error "Connect an external display first"
    jq -e --arg name "$selected" '.[] | select(.name == $name and (.name | test("^eDP-|^HEADLESS-") | not))' >/dev/null <<<"$monitors" || json_error "Selected external display is no longer connected"
    if jq -e --arg name "$selected" '.[] | select(.name == $name and (.description // "" | contains("Xiaomi Corporation Mi Monitor 6638000013971")))' >/dev/null <<<"$monitors"; then
      external_mode=$(jq -r --arg name "$selected" '
        .[] | select(.name == $name) | (.availableModes // []) as $modes
        | ([$modes[] | select(test("^2560x1440@(59\\.95|60(\\.00)?)(Hz)?$"))] | first)
          // ([$modes[] | select(test("^1920x1080@(60(\\.00)?|59\\.94)(Hz)?$"))] | first)
          // empty | sub("Hz$"; "")' <<<"$monitors")
      [[ -n "$external_mode" ]] || json_error "No supported 60 Hz mode found for the Xiaomi display"
      external_scale=1
    fi
  fi

  while IFS= read -r output; do
    [[ -n "$output" && "$output" != "$selected" ]] || continue
    is_safe_output_name "$output" || json_error "Unsupported display name"
    disable_externals+=$'\nhl.monitor({ output = "'"$output"$'", disabled = true })'
  done <<<"$external_names"

  case "$profile" in
    laptop)
      run_layout "$profile" "$internal" "hl.monitor({ output = \"$internal\", disabled = false, mode = \"preferred\", position = \"auto\", scale = \"auto\" })${disable_externals}
$(normal_workspaces_lua "$internal")" ;;
    external)
      run_layout "$profile" "$selected" "hl.monitor({ output = \"$selected\", disabled = false, mode = \"$external_mode\", position = \"auto\", scale = $external_scale })
hl.monitor({ output = \"$internal\", disabled = true })${disable_externals}
$(normal_workspaces_lua "$selected")" ;;
    extend)
      run_layout "$profile" "$internal" "hl.monitor({ output = \"$internal\", disabled = false, mode = \"preferred\", position = \"auto\", scale = \"auto\" })
hl.monitor({ output = \"$selected\", disabled = false, mode = \"$external_mode\", position = \"auto\", scale = $external_scale })${disable_externals}
$(normal_workspaces_lua "$internal")" ;;
    mirror)
      run_layout "$profile" "$internal" "hl.monitor({ output = \"$internal\", disabled = false, mode = \"preferred\", position = \"auto\", scale = \"auto\" })
hl.monitor({ output = \"$selected\", disabled = false, mode = \"$external_mode\", position = \"auto\", scale = $external_scale, mirror = \"$internal\" })${disable_externals}
$(normal_workspaces_lua "$internal")" ;;
  esac
}

require_command "$hyprctl_bin"
require_command jq
case "${1:-status}" in
  status) status ;;
  apply) apply "${2:-}" "${3:-}" ;;
  *) json_error "Usage: screen-manager.sh [status|apply PROFILE [OUTPUT]]" ;;
esac
