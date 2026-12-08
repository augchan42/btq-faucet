# BTQ Faucet Deployment Commands

## Install Systemd Service

```bash
sudo cp /home/oasis/projects/btq-faucet/btq-faucet.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable btq-faucet
sudo systemctl start btq-faucet
```

## Install Nginx Config

```bash
sudo cp /home/oasis/projects/btq-faucet/nginx/faucet.conf /etc/nginx/sites-available/faucet
sudo ln -sf /etc/nginx/sites-available/faucet /etc/nginx/sites-enabled/faucet
sudo nginx -t && sudo systemctl reload nginx
```

## Verify

```bash
sudo systemctl status btq-faucet
curl -I https://faucet.qdayanon.com
```

## Logs

```bash
sudo journalctl -u btq-faucet -f
sudo tail -f /var/log/nginx/faucet.access.log
```
