# BTQ Faucet Deployment

How the live faucet is run. Commands are in [DEPLOY_COMMANDS.md](DEPLOY_COMMANDS.md).

Runs on **epsilon** (15.235.183.125), user `oasis`. One faucet process serves two domains:

| Domain | Path to this box | TLS |
|---|---|---|
| `faucet.qdayanon.com` | direct | certbot, on this box |
| `faucet.bitcoinquantum.com` | Cloudflare, then plain HTTP on port 80 | Cloudflare |

`nginx/faucet.conf` is the complete live file for both (`/etc/nginx/sites-available/faucet`).
For `faucet.bitcoinquantum.com` nginx takes the client IP from `CF-Connecting-IP`,
trusted only from Cloudflare's ranges. Without it, every visitor on that domain shares
a few Cloudflare IPs' rate-limit buckets, in nginx and in the app. **Cloudflare's ranges
are copied in by hand** (from cloudflare.com/ips, 2026-12-08). If they change, update the
list; until then, visitors from a new range share buckets again.

## Node

BTQ Core **v0.6.0-testnet** (Dilithium5). Genesis
`000000e99ba14ab7b5feb7f2f290931e22472a69714c7081a2c6fe82b0d48ee2`.

- Binary: the release zip, unpacked in `~/opt/btq-v0.6.0/` (sha256 of `linux-x86_64.zip`
  `8074c27e9004525f424225cb4f2cc2263c5c253479a8aba5dab909296fa2aab8`).
  `~/projects/btq-core/src/btqd` is an older v0.5.0 build; do not run it on this datadir.
- Service: user unit `btqd.service` plus drop-in `btqd.service.d/v060.conf`; copies in
  [`deploy/`](deploy/).
- Config `~/.btq/btq.conf`: testnet RPC on 127.0.0.1:18334, user `btqrpc`.
- The log line `Unable to bind to 127.0.0.1:18334 ... probably already running` at
  startup is harmless: RPC does bind there; a second listener that defaults to the same
  port fails.

v0.6.0 is a new chain, not an upgrade. The v0.5.0 (Dilithium2) chain and its wallet were
moved aside on 2026-12-08 to `~/.btq/test.dilithium2-v0.5.0-moved-20261208`. Its coins
cannot be spent on v0.6.0.

## Faucet wallet

- Wallet `faucet` (descriptor, sqlite) at `~/.btq/test/wallets/faucet/`.
- Address: `tbtq1qtkqrn5e9fq5hslk4z5zuep6mptuxc0fs8zzmvd`, set as `FAUCET_ADDRESS`. Change
  goes back to it.
- **Not encrypted**, because the faucet signs without a passphrase. Anyone with shell
  access to `oasis` can spend it. Acceptable for testnet coins only.
- Backup: `~/backups/btq-faucet/faucet-v060-20261208.dat` (`backupwallet`). It is on the
  same disk, so it guards against wallet corruption, not against losing the box.
- Retired v0.5.0 address: `tbtq1qx5t28n7k0a47erlwwdz99mhf9whvdz4nqyzj3p`.

The wallet is refilled by people sending testnet BTQ to the address. The page shows it
above the footer, and `GET /api/health` returns it with the balance:

```bash
curl -s https://faucet.qdayanon.com/api/health
# {"status":"ok","address":"tbtq1q...","balance":0,...}
```

Nothing alerts when the balance runs out; every claim then fails.

## Faucet service

User unit `btq-faucet.service` (from [`btq-faucet.user.service`](btq-faucet.user.service)).
`oasis` has linger on, so user units start at boot without a login.

- Reads `server/.env` through systemd `EnvironmentFile`. dotenv also reads the root
  `.env` but cannot override a variable already set, so **`server/.env` is the one in
  effect**. Keep the two in step.
- The system unit `/etc/systemd/system/btq-faucet.service` (from `btq-faucet.service`) is
  disabled. Leave it so: if both run, they fight over port 8008.

### Settings in effect (2026-12-08)

| Setting | Value | Note |
|---|---|---|
| `HCAPTCHA_SITEKEY` / `SECRET` | empty | captcha is **off**; abuse is limited only by the browser PoW and rate limits |
| `HEALTH_API_KEY` | empty | `/api/health` gives balance to anyone; it is public on chain anyway |
| `ALLOWED_ORIGINS` | empty | WebSocket accepts any origin |
| `PORT` | 8008 | nginx upstream |

## Ports

- `btqd` P2P: 19333 (all interfaces)
- `btqd` testnet RPC: 18334 (localhost)
- faucet: 8008 (localhost; Docker holds 3000)

## History

- 2026-01: written by Chris Tam (upstream `en-tropyc/btq-faucet`).
- 2026-04-09: forked and deployed here on the testnet of the day.
- 2026-11-04: `btqd` failed on a block-database rebuild after a reboot; the faucet stayed
  down until 2026-12-08.
- 2026-12-08: moved to v0.6.0 (PRs #1–#4): node-backed address validation (v0.6.0
  Dilithium addresses are `tbtq1z…`), upstream security fixes, one nginx file for both
  domains, and the address shown on the page.
