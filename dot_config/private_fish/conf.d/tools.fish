status is-interactive; or return

# GPG
if command -q gpgconf
    gpgconf --launch gpg-agent >/dev/null 2>&1
end

# Prompt
if command -q starship
    function starship_transient_prompt_func
        starship module character
    end

    starship init fish | source
    enable_transience
end
