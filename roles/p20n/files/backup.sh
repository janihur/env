#!/bin/bash

# local and remote backup

set -o errexit
set -o nounset
# set -o xtrace

# destinations
declare -r buffalo=/media/${USER}/BuffaloMS
declare -r lacie=/media/${USER}/LaCie750GB
declare -r remote='mini-1.private.cloud:/mnt'

declare -r rsync='rsync -hprtP'

function header () {
  local color=$(tput bold; tput setaf 2)
  local reset=$(tput sgr0)
  local cols=$(($(tput cols) - 2 ))

  echo "${color}"
  printf "# "
  printf -- '-%.0s' $(seq 1 ${cols})
  echo "# ${@}"
  printf "# "
  printf -- '-%.0s' $(seq 1 ${cols})
  echo "${reset}"
}

# -----------------------------------------------------------------------------
# ~/Pictures/family-album

function backup-family-album () {
  # make all local files read-only
  find ~/Pictures/family-album -type f -perm -u+w -exec chmod a=r '{}' \;

  header "family album to: ${buffalo}"
  # Buffalo mounts read only
  sudo mount -t hfsplus -o remount,force,rw /dev/sdb2 ${buffalo}
  ${rsync} ~/Pictures/family-album/ ${buffalo}/valokuvat/perhe-albumi

  header "family album to: ${lacie}"
  ${rsync} ~/Pictures/family-album/ ${lacie}/valokuvat/perhe-albumi

  header "family album to: ${remote}"
  ${rsync} ~/Pictures/family-album/ ${remote}/family-pictures
}

# -----------------------------------------------------------------------------
# ~/src git repositories

function backup-git-repositories () {
  local src_backup_dir="/tmp/src-$(date +%F-%H%M)"
  mkdir -p "${src_backup_dir}"

  for repopath in ~/src/*
  do
    header "src git repo: ${repopath}"
    pushd ${repopath} > /dev/null
    if [[ -d .git ]]
    then # a git repository
      set +o errexit
      remote_url=$(git config --get remote.origin.url)
      r=$?
      set -o errexit
      if (( $r ))
      then # local repository -> archive
        echo "  local git repository, backing up"
        reponame=$(basename ${repopath})
        # make archive
        git archive --format=tar.gz --output=${src_backup_dir}/${reponame}.tar.gz HEAD
      else # remote exists -> list status
        echo "  remote git repository, status only"
        # TODO
        echo "  remote: ${remote_url}"
        echo "  local changes:"
        git status --porcelain
        echo "  unpushed commits:"
        set +o errexit
        git log @{push}..
        set -o errexit
      fi
    else
      echo "  not a git repository, skipped"
    fi
    popd > /dev/null
  done

  # copy src_backup_dir to destinations
  # TODO

}

# -----------------------------------------------------------------------------

if [[ ! -d ${buffalo} ]]
then
  echo "ERROR: directory ${buffalo} not available"
  exit 1
fi

if [[ ! -d ${lacie} ]]
then
  echo "ERROR: directory ${lacie} not available"
  exit 1
fi

backup-family-album
backup-git-repositories