# runelite-web

Run RuneLite in a browser by running the standard desktop client inside a
container and streaming its X11 display through noVNC.

![RuneLite Web demo](demo.png)

`runelite-web` is not a browser-native OSRS client rewrite. It keeps the normal
RuneLite client, plugin system, cache behavior, and official-world networking
intact, while the browser handles the display plus keyboard and mouse input.

## Run

From the repository root:

```sh
bash web/run.sh
```

Then open:

```text
http://127.0.0.1:6080/
```

The web endpoint binds to localhost by default. Keep it that way unless the
instance is behind an authenticated TLS reverse proxy.

For Jagex Account setup, environment variables, Docker Compose usage, and
security notes, see [web/README.md](web/README.md).

## Project Layout

- [web](web) - Docker, noVNC, startup scripts, and web runtime documentation
- [cache](cache/src/main/java/net/runelite/cache) - RuneLite cache libraries
- [runelite-api](runelite-api/src/main/java/net/runelite/api) - RuneLite API
- [runelite-client](runelite-client/src/main/java/net/runelite/client) - RuneLite desktop client and plugins

## License

RuneLite is licensed under the BSD 2-clause license. See [LICENSE](LICENSE).
