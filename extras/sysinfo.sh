#!/bin/sh
# CPU and memory in use, and the battery if there is one, for the tmux status
# bar (see tmux.conf) and the Neovim statusline (lua/config/ui.lua).
# CPU is the share of all cores that is busy; memory is what apps hold
# (on macOS: active + wired + compressed, like Activity Monitor's "used").
case "$(uname)" in
Darwin)
	cores=$(sysctl -n hw.ncpu)
	cpu=$(ps -A -o %cpu= | awk -v n="$cores" '{ s += $1 } END { printf "%d", s / n }')
	mem=$(vm_stat | awk '
		/page size of/ { size = $8 }
		/Pages active/ { used += $3 }
		/Pages wired down/ { used += $4 }
		/Pages occupied by compressor/ { used += $5 }
		END { printf "%.1fG", used * size / 1073741824 }')
	bat=$(pmset -g batt 2>/dev/null | grep -o '[0-9]*%' | head -1)
	;;
*)
	cpu=$(awk '{ printf "%d", $1 * 100 / n }' n="$(nproc)" /proc/loadavg)
	mem=$(awk '/MemTotal/ { t = $2 } /MemAvailable/ { a = $2 } END { printf "%.1fG", (t - a) / 1048576 }' /proc/meminfo)
	bat=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1)
	[ -n "$bat" ] && bat="$bat%"
	;;
esac
printf '%s %s%%  %s %s' "" "$cpu" "󰍛" "$mem"
[ -n "$bat" ] && printf '  %s %s' "󰁹" "$bat"
exit 0
