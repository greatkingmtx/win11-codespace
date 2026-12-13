# win11-codespace

Free persistent Windows 11 on GitHub Actions: real Windows 11 Pro in QEMU/KVM inside Docker, not a Server or test image.

- 4 vCPU / 12 GB RAM for the guest (runner has 4 vCPU / 16 GB)
- Sparse disk up to 64 GB (file grows only with real data)
- Keeps itself alive with an automatic backup + restore every 6 hours

## Remote access (three ways)

**RDP over Tailscale (best quality)**
1. Install Tailscale on your phone, log into the same account as the repo's TS_AUTH_KEY.
2. In the admin console (tailscale.com/admin) find the machine `win11-actions`.
3. RDP (Microsoft Remote Desktop app) to `<that-ip>:3389`, user `Matin`, your WIN_PASSWORD.

**Browser (no account, no VPN)**
Every run opens a cloudflared quick tunnel. Open the run page, expand the "Web access via cloudflared" step, and use the `WEB URL` line. It changes every run.
For a stable domain: create a Cloudflare named tunnel and add its token as the `CF_TUNNEL_TOKEN` secret.

**RustDesk (installed inside the guest)**
RustDesk 1.5.5 is installed silently during first install with a permanent password equal to WIN_PASSWORD. On the RustDesk window the ID appears; connect from the RustDesk app on your phone with that ID and the password.

## Backup (automatic)

- First backup: ~4 h after start (input `backup_minutes`, default 240).
- Then every 60 min while the job runs.
- Chunked at 1.9 GB to fit GitHub's 2 GB release-asset cap; checksums in SHA256SUMS.
- Stored as releases `win-YYYYMMDD-HHMMSS` on this repo.
- On a schedule run (every 6 h) the newest backup is restored automatically.

Restore manually: Actions > windows11-desktop > Run workflow > set `restore_tag`.

## One-time setup

1. Are you `greatkingmtx`? Then this repo is already yours. Otherwise fork it (public, so the runner is the bigger 4-vCPU type).
2. Set these secrets (Settings > Secrets and variables > Actions):
   - `WIN_PASSWORD` — Windows password for user `Matin`
   - `TS_AUTH_KEY` — Tailscale auth key, **Reusable** must be enabled (one-use keys die after the first run)
   - `BACKUP_TOKEN` — fine-grained PAT with Contents: read/write on this repo
   - `CF_TUNNEL_TOKEN` (optional) — for a stable domain instead of a random one
3. Actions > windows11-desktop > Run workflow.

## Notes / risks

- The 6-hour cap is a GitHub hard limit; the workflow schedules the backup to finish by minute 330.
- GitHub's Terms forbid using Actions as a personal desktop; a documented outcome is account suspension. Keep this in a throwaway account.
- Windows 11 needs TPM 2.0: dockur emulates it automatically, no action needed.
- The disk is sparse, so backups are smaller than 64 GB.
