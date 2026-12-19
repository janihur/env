#!/bin/bash

set -o errexit
# set -o xtrace

declare -r usb1="/media/${USER}/USB DISK" # 4GB
declare -r usb2="/media/${USER}/PUBLIC" # 32GB

if [[ -d ${usb1} ]]
then
  usb_root="${usb1}"
  usb_size=4
fi

if [[ -d ${usb2} ]]
then
  usb_root="${usb2}"
  usb_size=32
fi

if [[ ! -v usb_root ]]
then
    echo "ERROR: no usb drive available"
    exit 1
fi

backup_dir="${usb_root}/$(date +%F-%H%M)"

if [[ -d ${backup_dir} ]]
then
  echo "ERROR: $backup_dir already exists, not overwriting"
  exit 1
fi

mkdir "$backup_dir"

echo "# ~/.password-store"
# will ask password
declare -r key=$(gpg --list-secret-keys | head -4 | tail -1)
gpg --output "$backup_dir/private.pgp" --armor --export-secret-key ${key}
cp --recursive ~/.password-store "$backup_dir"

echo "# ~/Documents"
cp --recursive ~/Documents "$backup_dir"

if (( ${usb_size} > 8 ))
then
  echo "# ~/Pictures/family-album/"
  rsync -hprtP --mkpath --modify-window=1 ~/Pictures/family-album/ "${usb_root}/valokuvat/perhe-albumi"
fi