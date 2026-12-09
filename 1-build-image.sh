#! /usr/bin/env bash

set -eu

echo "* Build Image *"

source set-host-envars

echo "..Building base image"
podman image build \
    --build-arg ADMIN_USER=$USER \
    --build-arg ADMIN_FULLNAME="Administrator" \
    --build-arg ADMIN_PASSWD="${ADMIN_PASSWD}" \
    --build-arg TIME_ZONE="$(timedatectl | grep 'Time zone' | sed 's/^.*zone: //' | sed 's/ .*$//')" \
    --compress \
    --pull=newer \
    --tag $IMAGE_NAME \
    $NVIDIA_FLAGS \
    $SECURITY_FLAGS \
    --squash-all \
    .

echo ""
podman image list

echo "* Finished Build Image *"
echo ""
