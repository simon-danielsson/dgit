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
  
**Dgit** is built for people that want a low-friction solution to organizing and
keeping track of git repositories stored in a git server on their local network
  
---
<div id="install"></div>

## Install
  
#### Clone this repo and run the provided [install script](install.sh) (at your own risk).
``` bash
git clone --depth=1 https://github.com/simon-danielsson/dgit.git
cd dgit
chmod +x install.sh
./install.sh
```

#### 4. Done
  
---
<div id="usage"></div>
  
## Usage
   
### Preliminary warning before continuing

`dgit` runs shell commands on the ssh server address you provide; these shell
commands include `find` and `rm -rf`. Be smart, and run this program on a
test-server/directory first to verify that it's not going to break things.

### SSH Setup

On the client machine where you will be executing `dgit`, you have to make
sure the ssh connection can persist (so that the repo lookup runs faster), 
this is done via the options `ControlMaster`, `ControlPath` and `ControlPersist`. 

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

### Setup

After installing, run `dgit help` for details on usage.
    
---
<div id="license"></div>
  
## License
  
This project is licensed under the [MIT License](./LICENSE).  

