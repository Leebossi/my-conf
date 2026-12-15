## Setup on a new host

Clone this repo, then run the install script:

```
git clone https://github.com/Leebossi/my-conf.git
cd my-conf/terminal
./install.sh
```

This installs zsh (via Homebrew on macOS or apt on Debian/Ubuntu), oh-my-zsh,
the `zsh-autosuggestions` plugin, the `powerlevel10k` theme, and copies this
repo's [.zshrc](./.zshrc) and [.p10k.zsh](./.p10k.zsh) into `$HOME` (backing up
any existing files first). It's safe to re-run — already-installed pieces are
skipped or updated in place.

If zsh isn't your default shell yet, make it so with:

```
chsh -s $(command -v zsh)
```
