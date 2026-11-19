#! /bin/bash -l

set -eu

echo "** Root Scripts **"

mkdir --parents $HOME/Logfiles $HOME/Projects
for script in \
    base-packages.sh \
    trixie-cuda.sh \
    llvm-apt.sh \
    terralang.sh \
    gforth-from-source.sh

do
    ./$script

done

echo "** Finished Root Scripts **"
echo ""
