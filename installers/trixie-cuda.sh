#! /bin/bash -l

set -eu

source set-installer-envars
export LOGFILE=$HOME/Logfiles/trixie-cuda.log
rm --force $LOGFILE

if [[ "$(which nvidia-smi 2>/dev/null | wc -l)" -gt "0" \
    && "$(nvidia-smi --list-gpus 2>/dev/null | wc -l)" -gt "0" ]]

then

    # https://developer.nvidia.com/cuda-downloads?target_os=Linux&target_arch=x86_64&Distribution=Debian
    pushd /tmp > /dev/null
        rm --force $CUDA_REPO_PACKAGE

        echo "....Downloading $CUDA_REPO_URL"
        wget --quiet $CUDA_REPO_URL

        echo "....Installing $CUDA_REPO_PACKAGE"
        sudo dpkg -i $CUDA_REPO_PACKAGE \
            >> $LOGFILE 2>&1

        echo "...Saving $CUDA_KEYS"
        sudo cp $CUDA_KEYS /usr/share/keyrings/

        echo "....Installing CUDA compiler and libraries $CUDA_VERSION"
        sudo apt-get update \
            >> $LOGFILE 2>&1
        sudo apt-get -y install \
            cuda-compiler-${CUDA_VERSION} \
            cuda-libraries-${CUDA_VERSION} \
            >> $LOGFILE 2>&1

    popd > /dev/null
    echo "....CUDA compiler and libraries are installed"

else
    echo "....NVIDIA GPU not found - not installing CUDA"

fi
echo "....Finished"
echo ""
