<p align="center"><img src="assets/icon.webp" width="160" alt="KirraBackup icon"></p>

# KirraBackup

Safe automatic backup and restore for self-hosted Immich and
local/network folders — rclone engine, scheduled incremental/full
backups, simple web dashboard. **Originals untouched, no deletes by
default.**

## Screenshot

![KirraBackup dashboard (demo data)](docs/screenshot-dashboard.svg)

![KirraBackup & Sync in KirraNAS — unified jobs, Essential Eight checklist, Windows agent (demo data)](docs/screenshot-kirranas-module.svg)

**Testing:** step-by-step test guide with expected results — [TESTING.md](TESTING.md).

KirraSyncAU builds open, secure, subscription-free software. KirraBackup is led by founder Rasel Mahmud — concept, product vision and project management — with development executed by Ashi and Arizrah as part of the KirraSyncAU team.

## Vision: one backup product, three engines

KirraBackup combines **rclone** (cloud sync/mount, crypt encryption,
Windows agent), **Duplicati** (encrypted, deduplicated, versioned
backup) and **UrBackup** (PC file + whole-disk image client/server) —
all upstream, credited, never forked — under one unified job model
with **Essential Eight** regular-backup mapping and 3-2-1 checks.
Architecture and roadmap: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
KirraBackup also ships integrated in
[KirraNAS OS](https://github.com/KirraSyncAU/KirraNAS) as the
KirraBackup & Sync module.

## Features

- **Jobs:** any source → destination: local folders, SMB/NFS mounts,
  or rclone remotes (SFTP, S3, cloud drives, ...).
- **Modes:** Incremental (default, only changed files, never deletes),
  Full (dated snapshot folder), Mirror (`rclone sync`, deletes extras —
  only when explicitly chosen, with confirmation in the GUI).
- **Schedules:** hourly, daily, weekly, or custom cron, with
  missed-run catch-up. Run now and pause per job.
- **Immich preset:** backs up the library/upload files plus a Postgres
  database dump (`db_dump_cmd`) together, so a restore target can
  become the main Immich with albums, faces and users intact.
- **Basic presets** for new users (Photos/Immich, Documents, Whole
  folder) with sensible defaults; **advanced options** for exclude
  patterns, bandwidth limit, transfers and checksum.
- **Dashboard:** job cards with status, last run, files, size and log
  tail; add/edit jobs from the GUI.
- Python standard library only, no dependencies. If rclone is not
  installed, local-path jobs use a built-in copy engine with the same
  no-delete semantics.

> **Security:** first run opens the setup wizard (`/setup`): create your own admin login, or explicitly continue without login on a trusted LAN only and never
> port-forward the dashboard. Add login before any wider exposure.

## Quick install (Debian/Ubuntu)

One command, CasaOS-style — installs Python, downloads KirraBackup to
`/opt/kirrabackup`, creates a systemd service and starts it:

```bash
curl -fsSL https://raw.githubusercontent.com/KirraSyncAU/kirrabackup/main/install.sh | sudo bash
```

Then open `http://<host>:8766/` on your LAN.

Options: `--with-docker` / `--no-docker`, `--branch NAME`, `--dry-run`
(print actions, change nothing), `--uninstall` (add `--purge` to also
delete `/opt/kirrabackup`). Re-running the installer updates in place and
preserves `config.json` and state.

Manual install:

```bash
git clone https://github.com/KirraSyncAU/kirrabackup.git
cd kirrabackup
cp config.example.json config.json   # edit as needed
python3 app.py                       # http://localhost:8766/
```

> LAN only — never port-forward port 8766. First run: setup wizard at `/setup` (own admin login, or continue without login on a trusted LAN). Behind KirraNAS, its gatekeeper login is in front.

## Quick start

```bash
cp config.example.json config.json   # edit paths for your setup
python3 app.py                       # http://localhost:8766/
python3 app.py --demo                # try it with demo folders
```

Requires Python 3.9+ and [rclone](https://rclone.org) for network /
remote destinations.

## Docker

```bash
cp config.example.json config.json   # edit, add volume mounts in compose
docker compose up -d --build         # http://localhost:8766/
```

## Proxmox LXC

```bash
# On the Proxmox host (creates CT 121 by default):
bash lxc/create-proxmox-lxc.sh
# Inside a Debian/Ubuntu container:
bash lxc/install-in-lxc.sh
```

## Configuration

Jobs live in `config.json` (see `config.example.json`). Each job:
`name`, `type` (`folder` or `immich`), `source`, `destination`,
`mode` (`incremental`/`full`/`mirror`), `schedule`
(`hourly`/`daily`/`weekly`/`custom`), `time` (`"02:00"`), `cron`,
`exclude` (patterns), `bwlimit`, `transfers`, `checksum`, and for
Immich `db_dump_cmd`. Keep your real `config.json` private — it is
git-ignored.

## Restore

Point the target Immich at the backed-up library files and restore the
database dump into its Postgres, or copy a folder job's destination
back with rclone. A guided one-tap restore in the dashboard is on the
roadmap.

## Licence

MIT — see [LICENSE](LICENSE). Copyright Rasel Mahmud.

## Copyright

Copyright and takedown notices: see [COPYRIGHT.md](COPYRIGHT.md) — contact **KirraSyncAU@gmail.com**.
