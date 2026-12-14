#!/bin/bash
set -euxo pipefail                              # stop on any error, print each command
dnf clean all                                   # drop package caches
cloud-init clean --logs                         # cloud-init runs again on first boot
truncate -s 0 /etc/machine-id                   # every clone gets a new machine ID
rm -f /etc/ssh/ssh_host_*                       # every clone gets new SSH host keys
rm -f /root/.bash_history /home/*/.bash_history
journalctl --rotate && journalctl --vacuum-time=1s   # empty the logs
rm -f /home/ansible/.ssh/authorized_keys        # the build key must not stay in the image