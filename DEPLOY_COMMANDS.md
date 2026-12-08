# BTQ Faucet Deployment Commands

Run on epsilon as `oasis`. Background is in [DEPLOYMENT.md](DEPLOYMENT.md).

## Status

```bash
systemctl --user status btqd btq-faucet
curl -s https://faucet.qdayanon.com/api/health
BTQ="$HOME/opt/btq-v0.6.0/btq-cli -conf=$HOME/.btq/btq.conf -datadir=$HOME/.btq -testnet"
$BTQ getblockchaininfo | grep -E '"blocks|headers'
$BTQ -rpcwallet=faucet getbalances
```

## Deploy a change to the faucet

```bash
cd ~/projects/btq-faucet
git pull --ff-only origin main
(cd server && pnpm install)        # only if package.json changed
systemctl --user restart btq-faucet
journalctl --user -u btq-faucet -n 20 --no-pager
```

## Install the services (user units, no sudo)

```bash
mkdir -p ~/.config/systemd/user/btqd.service.d
cp deploy/btqd.service ~/.config/systemd/user/btqd.service
cp deploy/btqd.service.d/v060.conf ~/.config/systemd/user/btqd.service.d/v060.conf
cp btq-faucet.user.service ~/.config/systemd/user/btq-faucet.service
systemctl --user daemon-reload
systemctl --user enable --now btqd btq-faucet
```

## Install the nginx config (sudo)

```bash
sudo cp /etc/nginx/sites-available/faucet /etc/nginx/sites-available/faucet.bak-$(date +%Y%m%d)
sudo cp ~/projects/btq-faucet/nginx/faucet.conf /etc/nginx/sites-available/faucet
sudo nginx -t && sudo systemctl reload nginx
```

## Back up the wallet

```bash
$BTQ -rpcwallet=faucet backupwallet "$HOME/backups/btq-faucet/faucet-$(date +%Y%m%d).dat"
```

## Logs

```bash
journalctl --user -u btq-faucet -f
tail -f ~/.btq/test/debug.log
tail -f /var/log/nginx/faucet.access.log
```
