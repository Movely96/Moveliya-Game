#!/bin/bash
set -e
bash /usr/local/bin/plant-portal.sh
exec /usr/sbin/sshd -D -e
