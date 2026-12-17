#!/bin/bash
# Usage: ./build.sh <image-version>
set -euo pipefail
cd "$(dirname "$0")"                                        # run from 01-kickstart-packer/
VER=${1:?usage: ./build.sh <image-version>}
trap 'rm -rf build_key build_key.pub http/ks.cfg' EXIT      # always clean up, even on failure

mkdir -p http
rm -f build_key build_key.pub
ssh-keygen -t ed25519 -N '' -C packer-build -f build_key -q  # throwaway key, this build only
sed "s|__SSH_PUBKEY__|$(cat build_key.pub)|" ks.cfg.tpl > http/ks.cfg   # real kickstart, never committed

packer init .                                                 # download the qemu plugin
packer build -force -var image_version="$VER" -var ssh_key_file=build_key .