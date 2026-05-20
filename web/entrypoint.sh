#!/usr/bin/env bash
set -euo pipefail

display="${DISPLAY:-:99}"
screen_width="${SCREEN_WIDTH:-1280}"
screen_height="${SCREEN_HEIGHT:-800}"
screen_depth="${SCREEN_DEPTH:-24}"
vnc_port="${VNC_PORT:-5900}"
web_port="${WEB_PORT:-6080}"

pids=()

cleanup()
{
	for pid in "${pids[@]:-}"
	do
		if kill -0 "$pid" >/dev/null 2>&1
		then
			kill "$pid" >/dev/null 2>&1 || true
		fi
	done
}

trap cleanup EXIT INT TERM

Xvfb "$display" \
	-screen 0 "${screen_width}x${screen_height}x${screen_depth}" \
	-ac \
	-nolisten tcp \
	+extension GLX \
	+render \
	>/tmp/xvfb.log 2>&1 &
pids+=("$!")

sleep 1

DISPLAY="$display" fluxbox >/tmp/fluxbox.log 2>&1 &
pids+=("$!")

vnc_auth=("-nopw")
if [[ -n "${VNC_PASSWORD:-}" ]]
then
	password_file="/tmp/x11vnc.pass"
	x11vnc -storepasswd "$VNC_PASSWORD" "$password_file" >/dev/null
	vnc_auth=("-rfbauth" "$password_file")
fi

x11vnc \
	-display "$display" \
	-forever \
	-shared \
	-rfbport "$vnc_port" \
	-xkb \
	-noxrecord \
	-noxfixes \
	-noxdamage \
	"${vnc_auth[@]}" \
	>/tmp/x11vnc.log 2>&1 &
pids+=("$!")

websockify \
	--web=/opt/runelite-novnc \
	"$web_port" \
	"127.0.0.1:$vnc_port" \
	>/tmp/websockify.log 2>&1 &
pids+=("$!")

read -r -a java_args <<< "${JAVA_ARGS:-}"
read -r -a runelite_args <<< "${RUNELITE_ARGS:-}"

DISPLAY="$display" java "${java_args[@]}" -jar /app/runelite.jar "${runelite_args[@]}" &
runelite_pid="$!"
pids+=("$runelite_pid")

wait "$runelite_pid"
