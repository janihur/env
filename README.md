# env

Opinionated personal computer setup.

This is the next iteration of [jcode](https://bitbucket.org/janihur/jcode/).

Branches:
* `mint22` - [Linux Mint](https://www.linuxmint.com/) [22](https://www.linuxmint.com/rel_wilma.php) desktop. See also [Linux Mint 22 Desktop Setup Notes](desktop-mint22.md)

## SSH Key

Create new SSH key:
```
ssh-keygen -t -rsa -b 4096 -C 'jani@somewhere'
```

Add the public key to [GitHub](https://github.com/) and [Bitbucket](https://bitbucket.org/).

Check you can authenticate:
```
ssh -T git@github.com
ssh -T git@ssh.bitbucket.org
```

Add the key to all `private.cloud` and website hosts:
```
ssh-copy-id -f -i PUBLIC_KEY USER@HOST
```

## Essential Linux Tooling

```
sudo apt-add-repository ppa:ansible/ansible
sudo apt update

sudo apt install -y ansible git
```

## How To Run

```
ansible-playbook -vv default.yml --connection=local --ask-become-pass
```

## Roles

|Role    |Description|
|--------|-----------|
|`ai`    |Artificial intelligence tools.|
|`apps`  |Desktop applications.|
|`bbcbasic`|BBC Basic.|
|`common`|Common command-line tooling.|
|`emus`  |Emulators.|
|`p20n`  |Personalization.|
|`swdev` |Software development tools.|
|`xml`   |XML tooling (currently only Saxon).|

## Node.js

Use Node Version Manager (NVM) to enable right Node environment:
```
source ~/.nvm/activate.sh
```
