fish_add_path --global "$HOME/.local/bin" "$HOME/bin"

# Honor an explicit checkout override before consulting chezmoi.
if not set -q DOTFILES_DIR[1]; and command -q chezmoi
    set -l source_dir (chezmoi source-path); and set -gx DOTFILES_DIR "$source_dir"
end

set -gx EDITOR nvim
set -gx VISUAL nvim

# Share the Go workspace and executable directory with the Ansible role.
set -gx GOPATH "$HOME/.local/share/go"
set -gx GOBIN "$HOME/.local/bin"

# Use the GPG agent for SSH authentication with the YubiKey.
if command -q gpgconf
    set -gx SSH_AUTH_SOCK (gpgconf --list-dirs agent-ssh-socket)
end
