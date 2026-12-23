# Dotfiles

- `home/`: Dotfiles, symlinked into $HOME, so an edit in either place is live
- `default/`: System-level configurations, copied into place by the install scripts
- `install/`: Installation scripts
- `install/links`: Which files `./link` symlinks into $HOME on each platform
- `install/packages.arch`, `install/Brewfile`: Packages, per platform

## Setup

```sh
git clone git@github.com:dougrocha/dotfiles.git
cd dotfiles

./setup
```

## Linking

```sh
./link            # deploy
./link -n         # dry run
./link --prune    # deploy, and clean up links no longer needed
./link --help     # all options
```

## Keeping up

```sh
./update          # asks before updating each built tool (neovim, tmux, mise, ...)
./update neovim   # just one
./drift           # packages and /etc files that differ from the repo
./install/lint    # shellcheck every script
odin test install/linker    # the linker never touches the repo or your own files
```

Machine-only exports, such as API tokens, go in `~/.config/env.local`, outside the repo.

This is cause stow is too basic, and other tools are too complicated to use and install.

I don't want to be locked in and Odin is awesome.

Portfolio: [Portfolio](https://www.dougrocha.com)

## Inspiration

- [Omarchy](https://omarchy.org/)
- [Maria Solano](https://www.mariasolos.com/)
