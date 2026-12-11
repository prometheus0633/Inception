#!/bin/bash

set -e

exec /opt/portainer/portainer \
    --assets /opt/portainer \
    --data /data