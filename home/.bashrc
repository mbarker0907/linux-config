#
#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
alias hyprdocs='cd ~/docs/hyprland-wiki/content && glow'
export PATH="$HOME/.local/bin:$PATH"
eval "$(starship init bash)"
#alias ls='eza --icons=auto'
alias lt='eza --tree --icons=auto'
eval "$(zoxide init bash)"
eval "$(dircolors -b)"
export LS_COLORS="${LS_COLORS}:di=1;38;2;131;165;152"
getprs() { for n in $(gh pr list -R mbarker0907/warren --json number -q '.[].number'); do gh pr view "$n" -R mbarker0907/warren --json title,body -q '"# " + .title + "\n\n" + .body' > ~/Sync/warren/prs/pr-$n.md; done; }
alias wallreload='pkill hyprpaper; hyprpaper & disown'
alias rm='rm -I'
#fzf: Ctrl+R history search, Ctrl+T file picker, Alt+C jump to a folder
eval "$(fzf --bash)"
alias hc='nvim ~/.config/hypr/hyprland.lua'

# Use Neovim whenever a program asks for an editor (glow config, git commit, crontab -e...)
export EDITOR=nvim
export VISUAL=nvim
