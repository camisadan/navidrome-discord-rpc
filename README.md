# navidrome-discord-rpc

Run Navidrome Discord Rich Presence in Docker. The container connects to the
Discord desktop client's local IPC socket and displays the track currently
playing on your Navidrome server.

## Docker deployment

**Requirements:** Docker Engine with the Docker Compose plugin, and Discord's
desktop client running on the same Linux host as Docker. This is not a
headless Discord bot.

With the default `COVER_MODE=off`, the bridge looks up album artwork using
MusicBrainz and the Cover Art Archive. It sends the playing track's artist and
album names to MusicBrainz once when the track changes; no account or API key
is needed. Lookups are matched against the album and artist, and are limited
to one per second. If no confident match or cover is available, the presence
simply has no image. Set `COVER_MODE=navidrome` or `COVER_MODE=server` to use
Navidrome's own artwork instead.

The published image is:

```text
ghcr.io/camisadan/navidrome-discord-rpc:latest
```

### Configure

Clone the repository and create your environment file:

```bash
git clone https://github.com/camisadan/navidrome-discord-rpc.git
cd navidrome-discord-rpc
cp .env.example .env
nano .env
```

Set `NAVIDROME_USER` and `NAVIDROME_PASSWORD`. Set `PUID` and `PGID` to
the user and group running Discord, and `XDG_RUNTIME_DIR` to that session's
runtime directory. Find the values on the host with:

```bash
id -u
id -g
printf '%s\n' "$XDG_RUNTIME_DIR"
```

The default Navidrome address is `http://host.docker.internal:4533`. Change
`NAVIDROME_URL` in `.env` when Navidrome is running elsewhere.

### Start

Pull the published image and start the bridge:

```bash
docker compose pull
docker compose up -d
docker compose logs -f navidrome-discord-rpc
```

The container mounts the host user's runtime directory read-only so it can
reach Discord's `discord-ipc-N` socket. Discord must remain running in that
same host session.

To build the image locally instead:

```bash
docker compose build
docker compose up -d
```

Stop the stack with:

```bash
docker compose down
```

### Cover server

The optional cover server lets Discord load album artwork without exposing
Navidrome itself. Set these values in `.env`:

```dotenv
COVER_MODE=server
NAVIDROME_PUBLIC_URL=https://covers.example.com
```

Then start the additional service:

```bash
docker compose --profile covers up -d
```

The cover server listens on `127.0.0.1:4534`. Put a tunnel or reverse proxy
in front of that port and use its public HTTPS origin for
`NAVIDROME_PUBLIC_URL`. The bridge itself does not publish any ports.

### GHCR publishing

GitHub Actions builds and publishes `linux/amd64` and `linux/arm64` images
to GHCR when changes are pushed to `main`. Pushing a `v*` tag also publishes
a versioned image tag; the default branch is published as `latest`.

The workflow uses the repository's `GITHUB_TOKEN`, so no registry secrets are
needed. After the first publish, set the
[GHCR package visibility](https://github.com/camisadan/navidrome-discord-rpc/pkgs/container/navidrome-discord-rpc)
to **Public** if you want users to pull the image without authenticating. For a
private package, authenticate first with `docker login ghcr.io`.
