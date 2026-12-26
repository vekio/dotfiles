if not status is-interactive
    return
end

# GPG
if command -q gpgconf
    gpgconf --launch gpg-agent >/dev/null 2>&1
end

# Environment
if command -q direnv
    direnv hook fish | source
end

# Prompt
if command -q starship
    function starship_transient_prompt_func
        starship module character
    end

    starship init fish | source
    enable_transience
end
