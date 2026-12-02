<p align="center">
    <img src="media/logo.png" alt="dgit" width="110"/>
</p>
  
<p align="center">
  <em>Keep track of your git repositories in the CLI.</em>
</p>

<p align="center">
    <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="MIT License" />
  <img src="https://img.shields.io/github/last-commit/simon-danielsson/dgit/main?style=flat-square&color=blue" alt="Last commit" />
</p>
  
<p align="center">
  <a href="#info">Info</a> •
  <a href="#install">Install</a> •
  <a href="#usage">Usage</a> •
  <a href="#license">License</a>
</p>  
  
---
<div id="info"></div>

## Info
  
**dgit** is built for people that want a low-friction solution to organizing and
keeping track of git repositories stored in a git server on their local network.
  
---
<div id="install"></div>

## Prerequisites
- git
- ssh
- ldc (D compiler)
- a unix (e.g macOS or gnu/linux) ssh server
- ssh auth setup between machine and server
  
## Install
  
#### Clone this repo and run the provided [install script](install.sh) (at your own risk).
``` bash
git clone --depth=1 https://github.com/simon-danielsson/dgit.git
cd dgit
chmod +x install.sh
./install.sh
```

---
<div id="usage"></div>
  
## Usage
   
### WARNING!

**dgit** runs shell commands on the ssh server address you provide, including
`find` and `rm -rf`. Be smart - run this program in a test environment first to verify that it's not going to break stuff. I am not to be held accountable if you end up breaking your system.

### Setup

On the machine where you will be executing **dgit**, you have to configure
persistence of your ssh connections (so that repo lookups run faster).
This is done via the options `ControlMaster`, `ControlPath` and `ControlPersist`. 

``` conf
# ~/.ssh/config
# fill in the blanks "{}"

Host {hostname alias}
    HostName {ip address #.#.#.#}
    User {user}
    IdentityFile ~/.ssh/id_ed25519 # or wherever you've got that set up
    ControlPath ~/.ssh/cm-%r@%h:%p # leave this alone
    ControlMaster auto # leave this alone
    ControlPersist 5 # connection persists for 5 seconds
```
  
Run `dgit help` for details on usage.
    
---
<div id="license"></div>
  
## License
  
This project is licensed under the [MIT License](./LICENSE).  

