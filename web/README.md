# RuneLite Web

This is a web-delivered RuneLite runtime. It builds the normal RuneLite desktop
client, runs it in a virtual X11 display, and exposes that display through
noVNC so a browser can use it.

![RuneLite Web demo](../demo.png)

This is intentionally not a browser-native OSRS protocol implementation.
Official OSRS worlds use the same network path the normal RuneLite client uses,
while the browser only transports pixels, keyboard input, and mouse input.

## Run

From the repository root:

```sh
bash web/run.sh
```

Open:

```text
http://127.0.0.1:6080/
```

By default the container binds the web endpoint to localhost only. Keep it that
way unless you put a real authenticated TLS reverse proxy in front of it.

## Configuration

Set a VNC password before publishing the endpoint beyond localhost:

```sh
VNC_PASSWORD='change-me' bash web/run.sh
```

Useful environment variables:

```text
SCREEN_WIDTH=1280
SCREEN_HEIGHT=800
SCREEN_DEPTH=24
WEB_PORT=6080
VNC_PORT=5900
JAVA_ARGS=-Dsun.java2d.xrender=false
RUNELITE_ARGS=--safe-mode --noupdate
```

The `runelite-home` Docker volume persists RuneLite settings, cache files,
screenshots, and session data at `/home/runelite/.runelite` inside the
container.

Audio is not forwarded by this noVNC container. RuneLite will still run if the
game logs that the sound engine is unavailable.

## Jagex Accounts

RuneLite development builds cannot complete a Jagex Account login directly.
Use the upstream RuneLite development flow to generate launcher credentials,
then mount that file into this container.

1. Open the official RuneLite launcher configuration.
2. Add this to the launcher's client arguments:

```text
--insecure-write-credentials
```

3. Launch RuneLite from the Jagex Launcher once.
4. Confirm this file exists on the host:

```text
~/.runelite/credentials.properties
```

5. Run RuneLite Web with that file mounted:

```sh
RUNELITE_CREDENTIALS_FILE="$HOME/.runelite/credentials.properties" bash web/run.sh
```

If you are still running Docker through `sudo`, pass the absolute path:

```sh
sudo env RUNELITE_CREDENTIALS_FILE="/home/frank/.runelite/credentials.properties" bash web/run.sh
```

That file can log into your account without your password. Do not commit it,
copy it into the image, or share it. Delete it when you are done, or end active
sessions from your account settings on runescape.com if you need to invalidate
it.

To check whether the file exists and has plausible keys without printing token
values:

```sh
bash web/check-jagex-credentials.sh
```

If the checker cannot find the file and you use Wine, Flatpak, Bottles, or
Lutris for the Jagex Launcher, inspect that environment's home directory. The
generated `.runelite/credentials.properties` may not be in your normal host
home directory.

If your Docker install includes Compose v2, this equivalent command also works:

```sh
docker compose -f web/compose.yaml up --build
```

If `docker compose` fails with `unknown shorthand flag: 'f' in -f`, your Docker
CLI does not have the Compose plugin installed. Use `bash web/run.sh` or install
Docker Compose for your distribution.

If Docker reports that it cannot connect to
`unix:///var/run/docker.sock`, the Docker daemon is not running. On Arch:

```sh
sudo systemctl start docker
```

If that returns without output but Docker is still unreachable, check the
service and logs:

```sh
sudo systemctl status docker --no-pager -l
sudo journalctl -u docker -n 80 --no-pager
```

Also check that your shell is not pointing Docker at another daemon:

```sh
echo "${DOCKER_HOST:-}"
docker context ls
```

To start it automatically on boot:

```sh
sudo systemctl enable docker
```

To run Docker as your user instead of using `sudo`, add yourself to the Docker
group and start a new login shell:

```sh
sudo usermod -aG docker "$USER"
newgrp docker
```

## Security Notes

Run one container per player. Do not share a running instance between users.
Anyone with browser access to this session can control the RuneLite process and
see anything typed into it.

For remote access, terminate HTTPS and authentication outside this container
with a reverse proxy. The noVNC endpoint alone is not an account-security
boundary.

## Why This Shape

The upstream RuneLite client is a Swing/AWT Java application that loads the
injected game client and talks to official OSRS worlds over raw sockets. Current
browsers cannot open those sockets directly, and porting the injected client,
rendering stack, plugin system, Jagex auth flow, and cache/runtime loading to a
pure browser runtime is a separate rewrite. This container keeps those semantics
intact by running the supported desktop client and exposing the UI over the web.
