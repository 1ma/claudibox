#!/usr/bin/env bash

set -euo pipefail

VM_USER="$(id -un)"
VM_UID="$(id -u)"

set +x
incus launch images:debian/13/cloud claudibox \
  --config=boot.autostart=false \
  --config=cloud-init.user-data="$(sed "s/__USER__/$VM_USER/g" cloud-init.yaml)" \
  --config=security.nesting=true
set -x

incus exec claudibox -- cloud-init status --wait

incus config set claudibox raw.idmap="both $VM_UID 1000"

incus restart claudibox

incus config device add claudibox workspace disk \
  source=$HOME/workspace \
  path=/home/"$VM_USER"/workspace
