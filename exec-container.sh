#! /bin/bash

set -eu

source set-host-envars
podman container exec \
    --interactive \
    --tty \
    --user $USER \
    --workdir "/home/${USER}" \
    $CONTAINER_NAME \
    /bin/bash
