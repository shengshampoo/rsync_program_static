
#! /bin/bash

set -e

WORKSPACE=/tmp/workspace
mkdir -p $WORKSPACE
mkdir -p /work/artifact

# libressl
cd $WORKSPACE
aa=$(curl -s "https://api.github.com/repos/libressl/portable/releases/latest" | grep -Po '"tag_name": "v\K[0-9rc.-]+')
curl -sL https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/libressl-$aa.tar.gz | tar x --gzip
cd libressl-$aa
LDFLAGS="-static --static -no-pie -s" ./configure --prefix=/usr --disable-tests -disable-shared --enable-static
make
make install

# xxHash
cd $WORKSPACE
git clone https://github.com/Cyan4973/xxHash.git
cd xxHash
make
make install PREFIX=/usr

# rsync
cd $WORKSPACE
aa=$(curl -s "https://api.github.com/repos/RsyncProject/rsync/releases/latest" | grep -Po '"tag_name": "v\K[0-9rc.-]+')
curl -sL https://download.samba.org/pub/rsync/src/rsync-$aa.tar.gz | tar x --gzip
cd rsync-$aa
if [ $(uname -m) == "x86_64" ]; then
LDFLAGS="-static --static -no-pie -s" LIBS="-Wl,--start-group -lzstd -llz4 -lxxhash -lcrypto -lz -lidn2 -lunistring -Wl,--end-group" ./configure --prefix=/usr/local/rsyncmm --disable-roll-simd --enable-roll-asm --enable-md5-asm --enable-ipv6 --enable-acl-support --disable-md2man
elif [ $(uname -m) == "aarch64" ]; then
LDFLAGS="-static --static -no-pie -s" LIBS="-Wl,--start-group -lzstd -llz4 -lxxhash -lcrypto -lz -lidn2 -lunistring -Wl,--end-group" ./configure --prefix=/usr/local/rsyncmm --disable-roll-simd --enable-roll-asm --enable-ipv6 --enable-acl-support --disable-md2man
else
 exit 1
fi 
make
make install


cd /usr/local
tar vcJf ./rsyncmm.tar.xz rsyncmm

mv ./rsyncmm.tar.xz /work/artifact/

