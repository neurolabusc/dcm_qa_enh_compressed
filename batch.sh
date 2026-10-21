#!/bin/bash

# Each In/<syntax> folder holds the same enhanced DICOMs under one transfer syntax.
# All must convert to the single Ref set, which comes from the uncompressed copies.
set -u

# Test if command exists.
exists() {
    test -x "$(command -v "$1")"
}

#exenam is executable
# we assume it is in the users path
# however, this could be set explicitly, e.g.
#  exenam="/Users/rorden/Documents/cocoa/dcm2niix/console/dcm2niix" batch.sh
exenam=${exenam:-dcm2niix}

#basedir is folder with "Ref" and "In" subfolders.
# we assume it is the same same folder as the script
if [ -z ${basedir:-} ]; then
    basedir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
fi

indir=${basedir}/In
outdir=${basedir}/Out
refdir=${basedir}/Ref

exists $exenam ||
    {
        echo >&2 "I require $exenam but it's not installed.  Aborting."
        exit 1
    }

for d in "$indir" "$refdir"; do
    if [ ! -d "$d" ]; then
        echo "Error: Unable to find $d"
        exit 1
    fi
done

# detect big endian https://github.com/rordenlab/dcm2niix/issues/333
littleEndian=$(echo I | tr -d [:space:] | od -to2 | head -n1 | awk '{print $2}' | cut -c6)
endian=""
if [[ $littleEndian != "1" ]]; then
    echo "big-endian hardware: forcing little-endian NIfTIs"
    endian="--big-endian n"
fi

failed=""
for syntax in raw jpegls j2k rle jpeg; do
    out=${outdir}/${syntax}
    mkdir -p "$out"
    [ -n "$(ls "$out")" ] && rm "$out"/*
    cmd="$exenam $endian -b y -z n -f %s_%p -o $out ${indir}/${syntax}"
    echo "Running command:"
    echo $cmd
    $cmd
    status=$?
    if [ $status -ne 0 ] || ! diff -x '.*' -br "$refdir" "$out" -I ConversionSoftwareVersion; then
        failed="$failed $syntax"
    fi
done

if [ -n "$failed" ]; then
    echo "FAIL:$failed"
    exit 1
fi
echo "PASS: every transfer syntax matches Ref"
