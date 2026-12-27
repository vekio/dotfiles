status is-interactive; or return

# Follow the user's configured XDG directories when available.
if command -q xdg-user-dir
    alias dl 'cd -- (xdg-user-dir DOWNLOAD)'
    alias docs 'cd -- (xdg-user-dir DOCUMENTS)'
    alias projects 'cd -- (xdg-user-dir PROJECTS)'
end

alias dotdir 'set -q DOTFILES_DIR[1]; and cd -- "$DOTFILES_DIR"'
alias .. 'cd ..'
alias ... 'cd ../..'
alias .... 'cd ../../..'

# Listing
alias ls 'ls --color=auto'
alias l 'ls -lh'
alias ll 'ls -Ahl'

# Tools
alias reload 'exec fish'
alias pathlist 'printf "%s\n" $PATH'
