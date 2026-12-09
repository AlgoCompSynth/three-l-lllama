#! /bin/bash

set -eu

source set-installer-envars
export LOGFILE=$HOME/Logfiles/base-packages.log
rm --force $LOGFILE

echo "....Update"
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq \
    >> $LOGFILE 2>&1
echo "....Upgrade"
sudo apt-get upgrade -qqy \
    >> $LOGFILE 2>&1
echo "....Installing base packages"
sudo apt-get install -qqy \
    apt-file \
    bash \
    bubblewrap \
    build-essential \
    ccache \
    cmake \
    curl \
    dialog \
    faust \
    fennel \
    file \
    git \
    gnupg \
    libcurl4-openssl-dev \
    libedit-dev \
    libzstd-dev \
    love \
    lsb-release \
    luajit \
    man-db \
    neovim \
    nvtop \
    pd-lua \
    plocate \
    ripgrep \
    starship \
    sudo \
    time \
    tmux \
    tree \
    wget \
    xdg-utils \
    zlib1g-dev \
    >> $LOGFILE 2>&1
echo "....Base packages installed"
echo "....Finished"
echo ""
