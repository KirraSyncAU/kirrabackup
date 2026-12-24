# KirraBackup design 
GUI rclone backup app: local/network folder backup jobs + Immich preset.
- Jobs: source -> destination (local path, SMB/NFS mount, rclone remote), schedule, copy (no delete) default, optional sync with confirmation, exclude patterns, bandwidth limit.
- Immich preset: library/upload files + Postgres dump, targets backup hubs, restore flow with confirmation.
- Dashboard: job cards (last run, size, files, status, log tail), Run now, Pause, Restore (Immich), add/edit job form.
- Engine: rclone copy; scripts keep working if GUI dies. LAN-only no login v1, login before exposure.
- Packaging: Docker + Proxmox LXC like KirraEncode. MIT, github.com/KirraSyncAU/kirrabackup.
- Private config (real paths/IPs) outside public repo.
- Scheduling: recurring (hourly/daily/weekly/custom cron), run-now, missed-run catch-up.
- Modes: Incremental (default, only changed files), Full (re-copy all, dated snapshot folder), Mirror/sync (advanced, confirmation).
- Basic mode: recommended presets (Photos/Immich, Documents, Whole folder) with sensible schedule+incremental defaults.
- Advanced mode: rclone flags, exclusions, bandwidth, transfers, checksum, retention/versions.
- Roadmap/architecture (rclone+Duplicati+UrBackup, Essential Eight, Windows agent, KirraNAS integration): docs/ARCHITECTURE.md
