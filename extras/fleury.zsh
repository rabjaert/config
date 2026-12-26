# Fleury colours, the same as the Neovim theme: the prompt blocks in bronze and
# amber with dark text, and folders from ls in gold. Sourced from ~/.zshrc after
# ~/.p10k.zsh (install-mac.sh adds the line); remove that line to get the
# colours from ~/.p10k.zsh back.
typeset -g POWERLEVEL9K_OS_ICON_BACKGROUND='#b99468'
typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND='#0c0c0c'
typeset -g POWERLEVEL9K_DIR_BACKGROUND='#fcaa05'
typeset -g POWERLEVEL9K_DIR_FOREGROUND='#0c0c0c'
typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND='#3d2a00'
typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND='#0c0c0c'
typeset -g POWERLEVEL9K_TIME_BACKGROUND='#b99468'
typeset -g POWERLEVEL9K_TIME_FOREGROUND='#0c0c0c'
typeset -g POWERLEVEL9K_VCS_CLEAN_BACKGROUND='#66bc11'
typeset -g POWERLEVEL9K_VCS_UNTRACKED_BACKGROUND='#66bc11'
typeset -g POWERLEVEL9K_VCS_MODIFIED_BACKGROUND='#f0c674'
typeset -g POWERLEVEL9K_VCS_CONFLICTED_BACKGROUND='#de451f'
typeset -g POWERLEVEL9K_STATUS_OK_FOREGROUND='#66bc11'
typeset -g POWERLEVEL9K_STATUS_ERROR_BACKGROUND='#de451f'
typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND='#0c0c0c'
export LSCOLORS=Dxfxcxdxbxegedabagacad # folders in bold yellow
