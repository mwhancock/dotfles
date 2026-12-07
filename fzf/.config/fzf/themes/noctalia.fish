set -l fzf_theme_opts "\
--color=bg+:#4d463a
--color=bg:#16130f
--color=spinner:#e9e1da
--color=hl:#ffb4ab
--color=fg:#e9e1da
--color=header:#ffb4ab
--color=info:#e6c181
--color=pointer:#e9e1da
--color=marker:#d1c5b5
--color=fg+:#e9e1da
--color=prompt:#e6c181
--color=hl+:#ffb4ab
--color=selected-bg:#4d463a
--color=border:#4d463a
--color=label:#e9e1da"

if set -q FZF_DEFAULT_OPTS[1]; and test -n "$FZF_DEFAULT_OPTS"
    set -Ux FZF_DEFAULT_OPTS "$FZF_DEFAULT_OPTS
$fzf_theme_opts"
else
    set -Ux FZF_DEFAULT_OPTS "$fzf_theme_opts"
end
