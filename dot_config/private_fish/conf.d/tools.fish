status is-interactive; or return

# Start the agent used for signing and YubiKey-backed SSH.
if command -q gpgconf
    gpgconf --launch gpg-agent >/dev/null 2>&1
end

# Starship draws the full prompt using starship.toml. After Enter, Fish
# redraws the submitted command's prompt with only the configured symbol.
if command -q starship
    function starship_transient_prompt_func
        starship module character
    end

    starship init fish | source # Defines enable_transience.
    enable_transience
end
