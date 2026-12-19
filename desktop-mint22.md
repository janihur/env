# Linux Mint 22 Desktop Setup Notes

## Apple Wireless Mouse

Apple Magic Mouse (Bluetooth) setup:
```bash
bluetoothctl scan on
```

Then press search in `blueman-manager`.

For some reason the search didn't find the mouse before `bluetoothctl` command.

For some reason invertíng the mouse buttons (i.e. left-handed use) made the buttons "inaccurate" and very confusing.

## Backup

1. to USB stick: `backup-usb.sh`
  1. `.password-store`
  1. `~/Documents`
1. to two local + remote disks: `backup.sh`
  1. `~/Pictures/family-album`
  1. `~/src` - local repositories only

## Buffalo MiniStation Thunderbolt

* https://www.buffalotech.com/products/ministation-thunderbolt

The disk is formatted with [HFS Plus](https://en.wikipedia.org/wiki/HFS_Plus) file system developed by Apple. However Linux has good support for it. The only problem is the disk is mounted read-only by default.

```
$ df -aTh | grep /dev/sd | sort
Filesystem     Type             Size  Used Avail Use% Mounted on
/dev/sda1      vfat             511M  6,2M  505M   2% /boot/efi
/dev/sda2      ext4             229G   23G  195G  11% /
/dev/sdb2      hfsplus          932G   16G  916G   2% /media/jani/BuffaloMS
```

```
$ lsblk | grep sdb
NAME   MAJ:MIN RM   SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0 931,5G  0 disk 
├─sdb1   8:17   0   200M  0 part 
└─sdb2   8:18   0 931,2G  0 part /media/jani/BuffaloMS
```

```
$ findmnt /dev/sdb2
TARGET                SOURCE    FSTYPE  OPTIONS
/media/jani/BuffaloMS /dev/sdb2 hfsplus ro,nosuid,nodev,relatime,umask=22,uid=1000,gid=1000,nls=utf8
```

```
$ sudo fsck.hfsplus /dev/sdb2 
** /dev/sdb2
   Executing fsck_hfs (version 540.1-Linux).
** Checking Journaled HFS Plus volume.
   The volume name is BuffaloMS
** Checking extents overflow file.
** Checking catalog file.
** Checking multi-linked files.
** Checking catalog hierarchy.
** Checking extended attributes file.
** Checking volume bitmap.
** Checking volume information.
** The volume BuffaloMS appears to be OK.
```

Just force remount as `rw` (from [SuperUser](https://superuser.com/a/365270/78916)):
```
sudo mount -t hfsplus -o remount,force,rw /dev/sdb2 /media/jani/BuffaloMS
```

And now the disk is writable:
```
$ findmnt /dev/sdb2
TARGET                SOURCE    FSTYPE  OPTIONS
/media/jani/BuffaloMS /dev/sdb2 hfsplus rw,relatime,umask=22,uid=1000,gid=1000,nls=utf8
```

## Linux Console

Switching between desktop environment (GUI) and Linux console (TTY):

|Key                   |Environment|
|----------------------|-----------|
|`ctrl + alt + fn + f3`|console 1|
|`ctrl + alt + fn + f4`|console 2|
|`ctrl + alt + fn + f5`|console 3|
|`ctrl + alt + fn + f6`|console 4|
|`ctrl + alt + fn + f7`|desktop|

## Password Store

The default location is `~/.password-store`.

How to export/import the secret key:
```
# list keys
gpg --list-secret-keys --keyid-format long
# export
gpg --output private.pgp --armor --export-secret-key <KEY_ID>
# import
gpg --import private.pgp
```

When the key is copied to another machine it doesn't necessary work anymore because of wrong trust level. Set the [key's trust](https://stackoverflow.com/a/34132924/272735) to `ultimate`:
```
gpg --list-keys
[...]
gpg --edit-key <KEY_ID>
gpg> trust
[...]
  1 = I don't know or won't say
  2 = I do NOT trust
  3 = I trust marginally
  4 = I trust fully
  5 = I trust ultimately
  m = back to the main menu

Your decision? 5
Do you really want to set this key to ultimate trust? (y/N) y
```

## Firefox Setup

Enable Firefox account sync. For other settings see [firefox](http://devoops.metsankulma.net/firefox.html).

## Thunderbird Setup

See [Email client configuration overview](https://help.dreamhost.com/hc/en-us/articles/214918038-Email-client-configuration-overview).

```
Menu
 > View
  > Layout
   > Select: Classic View
```

```
Settings
 > Composition
  > Spelling
   > Uncheck: Enable spellcheck as you type
```

```
Menu
 > Tools
  > Message Filters
```
