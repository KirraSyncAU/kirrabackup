# KirraBackup — Testing Guide

How to test KirraBackup standalone and inside KirraNAS OS. Use test
folders/shares only — never your only copy of real data. Expected
result is given for every step.

![KirraBackup dashboard (demo data)](docs/screenshot-dashboard.svg)

*Standalone dashboard: job cards, status, Run now / Pause, add/edit job.*

![KirraBackup & Sync in KirraNAS (demo data)](docs/screenshot-kirranas-module.svg)

*KirraNAS module: unified jobs, Essential Eight checklist, Windows agent.*

## A. Standalone test (any Debian/Ubuntu, VM or LXC)

1. Demo mode first (no install, sample data):
   `python3 app.py --demo` → open `http://<host>:8766/`
   Expected: dashboard with "Demo Immich" and "Demo Documents" jobs.
2. Click **Run now** on Demo Documents.
   Expected: status changes to running, then idle with last-run time,
   file count and size; files appear in the destination folder.
3. Add a job: name `Test`, source = a test folder with a few files,
   destination = an empty test folder, mode Incremental, daily 02:00.
   **Save job**, then **Run now**.
   Expected: destination receives copies; originals untouched.
4. Change one source file, delete another, run again.
   Expected (Incremental): changed file updated; deleted file **still
   present** in destination (no deletes by default).
5. Full install test: run the installer from the README on a throwaway
   VM/LXC, open `http://<host>:8766/`, repeat steps 3–4.
   Expected: service survives reboot (`systemctl status kirrabackup`).
   LAN only — v1 has no login, never port-forward 8766.

## B. KirraNAS module test

Prereqs: KirraNAS portal `https://<nas>:8768`, admin login, a test
share/folder (e.g. `/srv/tank/test-src` with sample files) and an
empty destination (e.g. `/srv/tank/test-backup`).

1. Dock → **KirraBackup**. Expected: cloud remotes, connect-share
   wizard, unified jobs, Essential Eight checklist, Windows agent,
   sync job sections.
2. Unified job: name `Family photos`, source `/srv/tank/test-src`,
   destination `/srv/tank/test-backup`, engine
   **rclone versioned copy**, retention 30, schedule `0 2 * * *`
   → **Add job**. Expected: job listed; checklist ticks update
   (regular/scheduled).
3. **Run** the job. Expected: progress/log, success message, files in
   destination. Modify a source file, run again — previous version
   kept under `.kirra-versions/<date>/` in the destination.
4. **Verify** (restore test) on the job.
   Expected: verification result reported; checklist "restore tested"
   ticks. Also manually copy one file back from destination and open it.
5. Encryption (optional): add an rclone **crypt** remote, create a job
   with Encryption ticked to `crypt:Backups`.
   Expected: destination files are encrypted names/content; restore
   via the crypt remote returns readable files. Keep the crypt
   password safe — without it the backup cannot be read.
6. Off-site (optional): add a cloud remote (Drive/S3/B2/…), job
   destination `remote:Backups`. Expected: checklist "off-site" ticks
   after a successful run. This completes 3-2-1 with the local copy.

## C. Duplicati / UrBackup bundles (KirraNAS, 64-bit)

1. KirraBackup module → **Install Duplicati bundle** (and/or UrBackup),
   or App Store. Expected: install completes with health check;
   app appears in Installed Apps with green dot.
2. Open via Installed Apps → gatekeeper page → **Continue with
   KirraNAS** (front door), then the app's own admin login
   (neither upstream offers OIDC). Set a strong app admin password.
3. Duplicati: create a backup of the test share to a test destination
   with a passphrase; run; then Restore one file to a test folder.
   Expected: encrypted dedup backup; restored file opens correctly.
4. UrBackup: add a test PC client, run file backup, restore one file.
   Expected: client appears, backup completes, restore works.
   Whole-disk image backup: test only on a spare PC/VM.

## D. Windows agent (rclone)

1. KirraNAS → KirraBackup → **Windows agent**: set share name + time,
   **Download Windows agent (.ps1)**.
2. On a test Windows PC: right-click script → Run with PowerShell
   (allow execution policy prompt if asked). Enter NAS credentials
   when prompted — they are never stored in the script.
   Expected: rclone installed (winget), versioned copy to the NAS
   share, daily Scheduled Task "KirraBackup" created, log written.
3. Check Task Scheduler + NAS destination files; change a file, run
   the task manually. Expected: updated copy + previous version kept.
4. Optional mount: with WinFsp installed, NAS share mounts as `K:`.

## Troubleshooting

- **Job fails / rclone not found:** install rclone on the host
  (`sudo apt install rclone`); check destination path/permissions.
- **Cloud remote sign-in:** adding a remote opens rclone config in
  the Shell — complete the browser sign-in, then refresh the module.
- **SMB destination fails:** same network, correct share name and
  KirraNAS username/password; test with Connect-a-share wizard first.
- **Schedule didn't run:** host clock/timezone; Scheduler module shows
  the cron entry; missed-run catch-up runs on next start (standalone).
- **Restore looks empty:** check you opened the crypt remote (not the
  raw encrypted destination) and the right `.kirra-versions` date.
- **Windows script blocked:** run PowerShell as your user, allow the
  execution-policy prompt for this script only; check `kirrabackup.log`.

Report results (pass/fail per section) on GitHub issues. Credit:
KirraSyncAU builds open, secure, subscription-free software.
KirraBackup is led by founder Rasel Mahmud — concept, product vision
and project management — with development executed by Ashi and
Arizrah as part of the KirraSyncAU team.
