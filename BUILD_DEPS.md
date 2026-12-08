# BTQ Build Dependencies

Run commands one at a time:

## Install dependencies

```bash
sudo apt-get update
sudo apt-get install -y build-essential libtool autotools-dev automake pkg-config bsdmainutils python3 libevent-dev libboost-dev libboost-system-dev libboost-filesystem-dev libboost-thread-dev libdb++-dev libsqlite3-dev libminiupnpc-dev libnatpmp-dev libzmq3-dev systemtap-sdt-dev
```

## Build btqd

```bash
cd /home/oasis/projects/btq-core
./autogen.sh
./configure --disable-bench --disable-gui --disable-tests
make -j$(nproc)
```