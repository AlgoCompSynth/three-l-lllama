#! /bin/bash

set -eu

source set-host-envars

if [[ "$(uname -m)" == "x86_64" \
  && "$(which nvidia-ctk 2> /dev/null | wc -l)" -gt "0" \
  && "$(nvidia-ctk cdi list | grep gpu | wc -l)" -gt "0" ]]

then
  export NVIDIA_FLAGS="--device=nvidia.com/gpu=all"

else
  export NVIDIA_FLAGS=""

fi

podman container run \
    --detach \
    --name $CONTAINER_NAME \
    --hostname $CONTAINER_NAME \
    --replace \
    $NVIDIA_FLAGS \
    $SECURITY_FLAGS \
    $IMAGE_NAME \
    /sbin/init

podman container list --all --size
