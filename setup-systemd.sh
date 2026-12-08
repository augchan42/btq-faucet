sudo cp /home/oasis/projects/btq-faucet/btq-faucet.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable btq-faucet
sudo systemctl start btq-faucet
sudo systemctl status btq-faucet
