export KEYTIMEOUT=1
export EDITOR="nvim"
export VISUAL="nvim"

ZLE_RPROMPT_INDENT=0

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

typeset -U path PATH
path=(
  $HOME/.local/bin
  $HOME/.opencode/bin
  $HOME/.local/share/pnpm/bin
  $HOME/miniconda3/condabin
  $HOME/.nvm/versions/node/v26.13.0/bin
  $HOME/.cargo/bin
  /usr/local/cuda/bin
  $path
)
export PNPM_HOME="$HOME/.local/share/pnpm"
export CUDA_HOME=/usr/local/cuda

# 历史记录配置
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt inc_append_history
setopt share_history
setopt histignorespace
setopt hist_ignore_dups

# 加载 fzf (模糊搜索)
source /usr/share/doc/fzf/examples/key-bindings.zsh
source /usr/share/doc/fzf/examples/completion.zsh
export FZF_DEFAULT_OPTS="--info inline
--preview 'batcat --color=always --style=numbers --line-range :500 {} 2>/dev/null'
--preview-window right,hidden,wrap,border-horizontal
--bind 'ctrl-/:change-preview-window(60%|hidden)'"

# 加载自动补全插件
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# 加载 Powerlevel10k 主题
source ~/powerlevel10k/powerlevel10k.zsh-theme

# 应用 p10k 配置
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# 加载别名和工具
alias bat='batcat --number'
ls() { eza --icons "$@"; }
ll() { eza -lh --icons --group-directories-first "$@"; }
la() { eza -lah --icons --group-directories-first "$@"; }
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias fd='fdfind'
eval "$(zoxide init zsh)"

alias proxy_on='export http_proxy="http://127.0.0.1:7897"; export https_proxy="http://127.0.0.1:7897"; export all_proxy="socks5://127.0.0.1:7897"; echo "代理已开启: 127.0.0.1:7897"'
alias proxy_off='unset http_proxy; unset https_proxy; unset all_proxy; echo "代理已关闭"'
alias proxy_status='echo "HTTP_PROXY: $http_proxy"; echo "HTTPS_PROXY: $https_proxy"; echo "ALL_PROXY: $all_proxy"'

source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Zsh 的 Vi 模式
bindkey -v

# 修复 Vi 插入模式下的退格键失效问题
# 将两种常见的退格键编码（^? 和 ^H）绑定到删除动作
bindkey '^?' backward-delete-char
bindkey '^H' backward-delete-char
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^[[3~' delete-char

# kitty shell integration 不会自动进入 tmux，手动加载以保留光标形状等集成
if [[ -n "$KITTY_INSTALLATION_DIR" && -z "${KITTY_SHELL_INTEGRATION-}" && -z "${_ksi_state-}" ]]; then
  export KITTY_SHELL_INTEGRATION="enabled"
  autoload -Uz -- "$KITTY_INSTALLATION_DIR"/shell-integration/zsh/kitty-integration
  kitty-integration
  unfunction kitty-integration
fi

# 懒加载 nvm
nvm() {
  unset -f nvm node npm npx
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
  nvm "$@"
}
node() { unset -f node; nvm >/dev/null 2>&1; node "$@"; }
npm()  { unset -f npm;  nvm >/dev/null 2>&1; npm "$@"; }
npx()  { unset -f npx;  nvm >/dev/null 2>&1; npx "$@"; }


function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

# >>> conda initialize >>>
conda() {
  unset -f conda
  eval "$("$HOME/miniconda3/bin/conda" shell.zsh hook 2>/dev/null)"
  conda "$@"
}
# <<< conda initialize <<<
