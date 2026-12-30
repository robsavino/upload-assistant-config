# Upload Assistant Config (Podman / WSL2)

Sanitized Upload Assistant (`ghcr.io/audionut/upload-assistant:latest`)
configuration and hardened Podman wrapper synced across Mars and Saturn WSL2.

Secrets are never stored in this repository.

## Prerequisites

- Ubuntu 24.04 WSL2
- Podman:

```bash
sudo apt update && sudo apt install -y podman
```

## Setup on a new machine

1. Clone this repository into `~/podman/upload-assistant`:

   ```bash
   mkdir -p ~/podman ~/.secure && chmod 700 ~/.secure
   git clone https://github.com/robsavino/upload-assistant-config.git \
     ~/podman/upload-assistant
   ```

2. Create the local-only secrets file `~/.secure/upload-assistant.env`
   (`chmod 600`):

   ```dotenv
   TMDB_API_KEY=<your-tmdb-api-key>
   LST_API_KEY=<your-lst-api-key>
   ```

   ```bash
   chmod 600 ~/.secure/upload-assistant.env
   ```

3. Verify both keys load cleanly inside the container (prints lengths only,
   never the keys):

   ```bash
   CFG="$HOME/podman/upload-assistant/data/config.py"
   ARGS=(--rm --env-file "$HOME/.secure/upload-assistant.env")
   ARGS+=(-v "$CFG:/Upload-Assistant/data/config.py:ro")
   ARGS+=(--entrypoint python3 ghcr.io/audionut/upload-assistant:latest)
   PY="from data.config import config"
   PY+="; print('TMDB len:', len(config['DEFAULT']['tmdb_api']),"
   PY+=" 'LST len:', len(config['TRACKERS']['LST']['api_key']))"
   podman run "${ARGS[@]}" -c "$PY"
   ```

## Usage

- `./ua.sh` automatically mounts `/mnt/c/Users/robsa/Encoding` read-only at
  `/media` inside the container (identical path on Mars and Saturn). There is
  no need to copy encodes into `~/podman/upload-assistant/media/`.
- Run Upload Assistant via the wrapper, passing the container path under
  `/media`:

```bash
cd ~/podman/upload-assistant
./ua.sh /media/<Your.Encode.mkv>
```

## Syncing changes and upgrading

- **Config updates:** Edit `data/config.py` (always read any new secrets via
  `os.environ.get(...)` and add them to `~/.secure/upload-assistant.env` on
  each machine), then commit and push on one machine and `git pull` on the
  other.
- **Upgrade container image:**

```bash
podman pull ghcr.io/audionut/upload-assistant:latest
```

## Storage notes

- **Tracked in Git:** `.gitignore`, `README.md`, `ua.sh`, and sanitized
  `data/config.py`.
- **Media mount:** `/mnt/c/Users/robsa/Encoding` is bind-mounted read-only at
  `/media` inside the container.
- **Temporary files:** `tmp/` stays on WSL ext4
  (`~/podman/upload-assistant/tmp`) for fast scratch I/O and is ignored by Git.
- **Local-only (ignored):** `tmp/`, `media/`, `*.lwi`, `*.mkv`, `*.torrent`,
  and `~/.secure/upload-assistant.env`.
