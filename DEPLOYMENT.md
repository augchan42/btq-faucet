# BTQ Faucet Deployment

Runs on epsilon (15.235.183.125). nginx (`/etc/nginx/sites-enabled/faucet`) serves
both `faucet.qdayanon.com` and `faucet.bitcoinquantum.com` and proxies them to port 8008.

## Node

BTQ Core **v0.6.0-testnet** (Dilithium5, new testnet genesis `000000e99b...8ee2`),
the release binary at `~/opt/btq-v0.6.0/btqd`, run by the user unit `btqd.service`
with a drop-in at `~/.config/systemd/user/btqd.service.d/v060.conf`.

The v0.5.0 (Dilithium2) chain and its faucet wallet were moved aside on 2026-12-08 to
`~/.btq/test.dilithium2-v0.5.0-moved-20261208`. They are not usable on v0.6.0.

## Faucet Wallet

**Testnet Address (v0.6.0):** `tbtq1qtkqrn5e9fq5hslk4z5zuep6mptuxc0fs8zzmvd`

Previous (v0.5.0 chain, retired): `tbtq1qx5t28n7k0a47erlwwdz99mhf9whvdz4nqyzj3p`

## Service

User unit `btq-faucet.user.service`, installed as
`~/.config/systemd/user/btq-faucet.service` (no sudo; the user has linger enabled):

```bash
cp btq-faucet.user.service ~/.config/systemd/user/btq-faucet.service
systemctl --user daemon-reload
systemctl --user enable --now btq-faucet
journalctl --user -u btq-faucet -f
```

The system unit `/etc/systemd/system/btq-faucet.service` is disabled and should stay so.
If both run, they fight over port 8008.

The service reads `server/.env` (systemd `EnvironmentFile`). The root `.env` is
read by dotenv too, but cannot override variables already set, so keep the two in step.

## Ports

- `btqd` (testnet RPC): 18334
- `faucet` frontend: 8008 (or Docker conflict on 3000)
