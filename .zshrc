# vim: set foldmethod=marker :

OS="$(uname)"
[ "${OS}" = "Darwin" ] && stty discard undef # Default macOS ctrl-o discard

# . $HOME/.asdf/asdf.sh
# fpath=(${ASDF_DIR}/completions $fpath)

export PAGER=less
export EDITOR=nvim
export LESS='-g -i -M -R -W -x2 -S'
# export TERM=xterm-256color
export MAKEOBJDIRPREFIX=$HOME/.obj
export ANSIBLE_NOCOWS=1
export BR2_DL_DIR=~/buildroot/download

fpath=(~/.local/share/zsh-completions $fpath)

# Add color to the display of man
export LESS_TERMCAP_mb=$'\E[01;31m'
export LESS_TERMCAP_md=$'\E[01;31m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_so=$'\E[00;47;30m'
export LESS_TERMCAP_ue=$'\E[0m'
export LESS_TERMCAP_us=$'\E[01;32m'

[ -r /etc/os-release ] && . /etc/os-release

if [ "$ID" = "arch" ] || [ "$ID" = "debian" ]; then
  # gpg-agent
  unset SSH_AGENT_PID
  # ssh-agent として使う設定が無い環境 (コンテナなど) では、転送された agent をそのまま使う
  if grep -qs '^enable-ssh-support' ~/.gnupg/gpg-agent.conf && command -v gpgconf >/dev/null && [ "${gnupg_SSH_AUTH_SOCK_by:-0}" -ne $$ ]; then
      export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
  fi
fi


# Complement {{{1
# ---------------
autoload -Uz compinit #promptinit
compinit
# promptinit
# prompt walters
setopt always_last_prompt       # 候補をプロンプト下に出したあと、現在のプロンプトを再利用する。
setopt complete_in_word         # カーソル位置に*を置いたかのような保管をする。
setopt auto_list                # 候補がある場合、^Dを利用せずともTABだけで候補を表示する。
unsetopt bash_auto_list         # 2度補完キーを押した場合に候補を表示する。
setopt auto_menu                # メニュー補完を有効にする。
unsetopt menu_complete          # いきなりメニュー補完へ移行する。
setopt auto_param_keys          # 変数補完時に補完された記号を、次に入力されたものによって、必要ならば削除を行う。
setopt auto_param_slash         # 変数補完時にディレクトリ名である場合、末尾にスラッシュを付加。
setopt auto_remove_slash        # ディレクトリ名補完時に、後にデリミタを入力すると、補完されたスラッシュを削除。
unsetopt complete_aliases       # コマンドのオプション等の補完時に、そのコマンドエイリアスを内部的に置き換えない。
setopt glob_complete            # グロッビングパターンで補完した場合に、その結果を全て挿入せずメニュー補完とする。
setopt hash_list_all            # コマンド補完時にハッシュする。
setopt list_ambiguous           #
unsetopt list_beep              # 補完結果が1つにならない時にビープを鳴らす。
setopt list_packed              # 一覧行数を少なくする。
unsetopt list_rows_first        # 候補一覧を横進みとする。
setopt list_types               # 候補一覧に種類を表す記号を付ける。
unsetopt rec_exact              # 完全一致する場合は、他候補が存在する場合でも確定する。
# 近似補完, パス途中の補完を有効とする。
zstyle ':completion:*' completer _complete _approximate _prefix _ignored
# 方向キーで選択可能とする。
zstyle ':completion:*' menu true select
# マッチング時に小文字は大文字も対象に含める。
# "._-"の前は*を入れる。(ht.c → httpd.conf)
# 先頭一致に限らず、中間文字列マッチを有効とする。
# 但し、通常のマッチングで候補が無い場合のみ。
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z} r:|[._-]=* l:|=*'
# 指定コマンドで候補表示を無効にする。マッチングは有効。
zstyle ':completion:*:(rm|rmdir):*' menu false
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%BCompleting %d%b'
# zstyle ':completion:*:ping:*' hosts \
#     www.google.{com,co.jp}
# zstyle ':completion:*:ping:*' menu true
# zstyle ':completion:*:ping:*' sort false
zstyle ':completion:*:ssh:*' users \
    yoshihisa\
    y-yamano\
    rocky\
    alma\
    ubuntu\
    root
# zstyle ':completion:*:ssh:*' users-hosts \
#     user@{host1,host2}
zstyle ':completion:*:(ping|ssh):*' sort false
# 既に指定されている引数を候補としない。
zstyle ':completion:*:(less|rm|rmdir|cp|mv|vi|vim):*' ignore-line true
setopt completealiases
# ./configure での補完は危険なので置き換える。
configure-fake-help() {
    grep -- '^[ \t]*--[A-Za-z]' ${^words[1]} | egrep -v '\[|\]'
}
zstyle ':completion:*:configure:*:options' \
    command configure-fake-help
# ../ 候補としてカレントディレクトリを除外する。
zstyle ':completion:*' ignore-parents parent pwd
# }}}1

# Alias {{{1
# ----------
alias vi='nvim'
alias vim='nvim'
alias ls="ls --color=auto"
alias grep="grep --color=auto"
alias diff="diff --color=auto"
alias ip="ip -color=auto"
alias rm=" rm -iv"
alias mv=" mv -iv"
alias cp='cp -i --reflink=auto'
alias khal='LANG=C khal'
alias ikhal='LANG=C ikhal'
alias cal='LANG=C khal calendar'

# /etc/ssh/ssh_config で SendEnv が設定されているのを無視する為。
alias ssh='TERM=xterm ssh -F ~/.ssh/config'

alias -s {html,htm,pdf}=firefox

function extract() {
  case $1 in
    *.tar.gz|*.tgz) tar xzvf $1;;
    *.zip) unzip $1;;
    *.tar.bz2|*.tbz) tar xjvf $1;;
    *.gz) gunzip $1;;
    *.bz2) bzip2 -dc $1;;
    *.tar) tar xvf $1;;
  esac
}
alias -s {gz,tgz,zip,bz2,tbz,tar}=extract

alias n='playerctl next'
alias p='playerctl play-pause'
alias xclip='xclip -selection clipboard'
windowid() {
    xwininfo | awk '/Window id/{print$4}'
}
alias import-window="import -window \$(windowid)"

function bssh() {
  ssh -t $@ 'bash --rcfile <(echo -e '$(cat ~/.bashrc|base64)'|base64 -w0)'
}

function record() {
  # record terminal log
  dir=$1/log
  mkdir -p ${dir}

  # ToDo...
}

function mkwork() {
  # Change directory to personal tmp
  dir=$(whiptail --title "ディレクトリ作成" --inputbox "ディレクトリ名を入力" 10 60 "${HOME}/work/.$(date --iso-8601)" 3>&1 1>&2 2>&3)
  [ $? != 0 ] && return 1

  mkdir -p ${dir}
  unlink ~/work/latest || :
  ln -s ${dir} ~/work/latest
  cd ${dir}

  option=$(whiptail --title "オプション指定" --separate-output --checklist \
    "必要なオプションを撰択" 15 60 7 \
    "script" "ターミナルログを取得する" OFF \
    "norprompt" "RPROMPTを削除する" OFF \
    "project" "プロジェクトとして扱う" OFF \
    "nocow" "CoW を無効とする" OFF \
    3>&1 1>&2 2>&3)

  echo $option | while read op; do
    case $op in
    "script")
      echo "Option 1 was selected"
      ;;
    "norprompt")
      echo "Option 2 was selected"
      ;;
    "project")
      echo "Option 3 was selected"
      ;;
    "nocow")
      sudo chattr +C ${dir}
      ;;
    esac
  done


  # ToDo...
  # echo $option
}

function chwallpaper() {
  if [[ $1 == "boot" ]]; then
    feh --bg-scale ~/Sync/wallpaper/b1110b46-80ad-4585-b93c-cf4c550a625e.png --bg-scale ~/Sync/wallpaper/b1110b46-80ad-4585-b93c-cf4c550a625e.png --bg-fill ~/Sync/wallpaper/a9db2e1e-bab8-4071-8667-f0f23af9c6ca.png
  else
    feh --bg-fill ~/Sync/wallpaper/2ec475b3-173e-4ecb-b594-38bc3ca6e36a.jpg --bg-fill ~/Sync/wallpaper/2ec475b3-173e-4ecb-b594-38bc3ca6e36a.jpg --bg-fill ~/Sync/wallpaper/a9db2e1e-bab8-4071-8667-f0f23af9c6ca.png
  fi
}

function swrprompt() {
  if [ -n "$RPROMPT" ]; then
    unset RPROMPT
  else
    RPROMPT="%{${fg[yellow]}%}[%~]%{${reset_color}%}"
  fi
}

function checkip() {
  curl -s whatismyip.akamai.com -4
}

function checkweather() {
  curl -s 'ja.wttr.in/Chofu?format=v2'
}

function checkcert() {
  echo | openssl s_client -connect $1:${2:-443} 2>/dev/null | openssl x509 -noout -enddate
}

function pingtime() {
  ping $* | ts
}

function repos-tmux() {
    local repo="$(ghq list --full-path | fzf)"
    [ -z "$repo" ] && return
    local session="${repo//./_}"
    session="${session##*/}"

    if [ -z "$TMUX" ]; then
        tmux new-session -A -s $session -c $repo
    else
        tmux new-session -d -s $session -c $repo 2>/dev/null
        tmux switch-client -t $session
    fi
}
# }}}1

# Prompt {{{1
# -----------
autoload colors
colors

PROMPT="%{${fg[cyan]}%}%n%# %{${reset_color}%}"
RPROMPT="%{${fg[yellow]}%}[%~]%{${reset_color}%}"
[ -n "${REMOTEHOST}${SSH_CONNECTION}" ] &&
    PROMPT="%{${fg[cyan]}%}[%n@%{${fg[red]}%}%M%{${fg[cyan]}%}]%# %{${reset_color}%}"  &&
    RPROMPT="%{${fg[red]}%}[%~]%{${reset_color}%}"


setopt prompt_bang              # プロンプト文字列内の!を次に保存されるヒストリ番号に置換する。
setopt prompt_percent           # %記号の展開を行う。
setopt prompt_cr                # プロンプト文字列発生時に、復帰文字(CR)を出力する。
setopt prompt_sp                # PROMPT_CRオプションを改善する。
setopt transient_rprompt        # コマンド実行時に、右プロンプトを消去する。
# }}}1

# History {{{1
# ------------
histchars=!^#                   # Default. イベント呼び出し 簡略ヒストリ置換 コメント開始文字。
HISTFILE=~/.zsh_history         # HistoryFile.
HISTSIZE=10000                  # HistorySize (Memory).
SAVEHIST=10000                  # HistorySize (File).
setopt append_history           # シェル終了時に、ヒストリファイルにヒストリを上書きするのではなく追加する。
setopt extended_history         # ヒストリファイルを拡張フォーマットで保存する。
unsetopt hist_allow_clobber     # ファイルへのリダイレクトを行った際、ヒストリでは「>|」に置き換える。 setopt noclobber で有用。
setopt hist_beep                # ヒストリに無いものを取り出そうとしたときにベルを鳴らす。
setopt hist_expire_dups_first   # HISTSIZEに達したとき、重複があるものを消去する。
unsetopt hist_find_no_dups      # ラインエディタでヒストリ検索を行う際、一度見つかったものは更に先に重複したものがあってもないものとみなす。
unsetopt hist_ignore_all_dups   # ヒストリリストに登録する際、既に同じものがあればそれを削除する。
setopt hist_ignore_dups         # ヒストリリストに登録する際、直前のものと同じであれば登録しない。
setopt hist_ignore_space        # 先頭にスペースを入れた際に、ヒストリリストに登録しない。
setopt hist_no_functions        # 関数定義をヒストリリストから消去。
setopt hist_no_store            # history,fcコマンドは、ヒストリリストから消去する。
setopt hist_reduce_blanks       # 余分なスペースを、ヒストリリストに登録する際に削除する。
setopt hist_save_no_dups        # ヒストリファイルに保存する際、重複したコマンドラインは、古い方を削除する。
unsetopt hist_verify            # ヒストリ展開の際にいきなり実行せず、マッチしたものを一旦提示する。
setopt inc_append_history       # ヒストリリストに登録すると直ちに、ヒストリファイルにも追加で書き込む。
setopt share_history            # 稼働中のすべてのzshプロセスで、ヒストリリストを共有する。(悩み中)
# }}}1

# Key bind {{{1
# -------------
bindkey -e  # Emacs key-bindings

## Bash like Ctrl-W, Ctrl-Alt-H
zle -N backward-kill-space-word
backward-kill-space-word() {
  zle -f kill
  WORDCHARS='*?_-.[]~=/&;!#$%^(){}<>' zle .backward-kill-word
}

zle -N backward-kill-bash-word
backward-kill-bash-word() {
  zle -f kill
  WORDCHARS='' zle .backward-kill-word
}

bindkey   '^W' backward-kill-space-word
bindkey '^[^H' backward-kill-bash-word
# }}}1

# Change Directory {{{1
# ---------------------
DIRSTACKSIZE=50           # ディレクトリスタック数。
setopt auto_cd            # ディレクトリ名だけで移動する。
setopt auto_pushd         # cd コマンドで自動スタックする。
setopt cdable_vars        # / で始まらない && 存在しない場合、前に~を補って名前付きディレクトリへ。
setopt pushd_ignore_dups  # ディレクトリスタックに同じものは追加しない。
unsetopt pushd_minus      # ディレクトリスタックアクセス時に + / -を反転する。
unsetopt pushd_silent     # pushd / popd をサイレント動作とする。
unsetopt pushd_to_home    # pushd を引数なしで実行した場合、ホームディレクトリへ移動する。
unsetopt chase_dots       # cd の際に .. が含まれるとき、論理パスではなく物理パスとして解釈する。
                          # $ cd; ln -s /opt; cd opt; cd .. # によって / に移動することとなる。
unsetopt chase_links      # chase_dots と同様の効果を .. 以外にも適用する。
                          # cd -L/-P でも無効/有効にできる。
# }}}1

# Other Settings {{{1
# -------------------
# setopt correct           # Command revise
# setopt list_packed       # Complement closely
# setopt nolistbeep        # No Beep
# setopt multios           # multios (redirect)
zstyle ':completion:*' list-colors '' # ファイル属性に応じて表示形式を変更する。

## run-help
autoload -Uz run-help
(( ${+aliases[run-help]} )) && unalias run-help
alias help=run-help
autoload -Uz run-help-git run-help-ip run-help-openssl run-help-p4 run-help-sudo run-help-svk run-help-svn
# }}}1

# Git prompt {{{1
# ---------------
autoload -Uz vcs_info
setopt prompt_subst # プロンプトで、変数展開・コマンド置換・算術展開を施す。
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr "%F{cyan}+"
zstyle ':vcs_info:git:*' unstagedstr "%F{red}-"
zstyle ':vcs_info:*' formats "%F{green}%c%u[%b]%f"
zstyle ':vcs_info:*' actionformats '[%b|%a]'
precmd () { vcs_info }
RPROMPT=$RPROMPT'${vcs_info_msg_0_}'
# }}}1
function repos() {
    local repo=$(ghq list --full-path | fzf)
    if [ -n ${repo} ]; then
        echo ${repo}
        cd ${repo}
    fi
}
function works() {
    local work=$(find ${HOME}/work -mindepth 1 -maxdepth 1 -type d -not -path '*/\.*' | fzf)
    if [ -n ${work} ]; then
        echo ${work}
        cd ${work}
    fi
}

# Setting Include {{{1
# --------------------
if [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
elif [ -f /usr/share/fzf/key-bindings.zsh ]; then
    source /usr/share/fzf/key-bindings.zsh
fi
# }}}1

### Added by Zinit's installer
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit
### End of Zinit's installer chunk

zinit wait lucid for \
 atinit"ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay" \
    zdharma-continuum/fast-syntax-highlighting \
 blockf \
    zsh-users/zsh-completions \
 atload"!_zsh_autosuggest_start" \
    zsh-users/zsh-autosuggestions

zinit ice lucid depth"1" blockf

: ${ZSH_LONGCMD_NOTIFY_THRESHOLD:=15}
: ${ZSH_LONGCMD_NOTIFY_EXCLUDE:="ssh vi vim nvim yay yum apt top htop journalctl neomutt"}

typeset -g __longcmd_start=0
typeset -g __longcmd_cmd=''

__wezterm_notify() {
  emulate -L zsh
  setopt localoptions noshwordsplit

  local title="${1:-done}"
  local body="${2:-}"

  printf '\e]777;notify;%s;%s\e\\' "$title" "$body" 2>/dev/null || printf '\e]9;%s\e\\' "$title: $body" 2>/dev/null
}

__longcmd_preexec() {
  emulate -L zsh
  setopt localoptions noshwordsplit

  local cmdline="$1"
  local -a words
  words=(${=cmdline})

  local i=1 cmd=""
  while (( i <= ${#words} )); do
    case "${words[i]}" in
      ([A-Za-z_][A-Za-z0-9_]#=*) (( i++ )) ;;
      (command|builtin|noglob|nocorrect|env) (( i++ )) ;;
      (*) cmd="${words[i]}"; break ;;
    esac
  done

  [[ -z "$cmd" ]] && cmd="$words[1]"

  if [[ " $ZSH_LONGCMD_NOTIFY_EXCLUDE " == *" ${cmd} "* ]]; then
    __longcmd_start=0
    __longcmd_cmd=''
    return 0
  fi

  __longcmd_start=$EPOCHSECONDS
  __longcmd_cmd="$cmdline"
}

__longcmd_precmd() {
  emulate -L zsh
  local end=$EPOCHSECONDS
  local elapsed=$(( end - __longcmd_start ))

  (( __longcmd_start > 0 )) || return 0

  if (( elapsed >= ZSH_LONGCMD_NOTIFY_THRESHOLD )); then
    __wezterm_notify "cmd done (${elapsed}s)" "$__longcmd_cmd"
  fi

  __longcmd_start=0
  __longcmd_cmd=''
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec __longcmd_preexec
add-zsh-hook precmd  __longcmd_precmd

typeset -A _abbr_cmd=(
  g        'git'
  gs       'git status --branch'
  gsw      'git switch'
  gswc     'git switch -c'
  gc       'git commit'
  gcm      'git commit -m'
  gb       'git branch -a'
  ga       'git add'
  gap      'git add -p'
  gca      'git commit --amend --no-edit'
  gd       'git diff'
  gds      'git diff --staged'
  gdt      'git difftool'
  gdts     'git difftool --staged'
  gl       'git --no-pager log --graph --oneline -n 10'
  gp       'git pull'
  gpush    'git push'
  nvim     'vi'
  vim      'vi'
  yays     "yay -Slq | fzf --multi --preview 'yay -Si {1}' | xargs -ro yay -S"
  yayr     "yay -Qq | fzf --multi --preview 'yay -Qi {1}' | xargs -ro yay -Rns"
)
typeset -A _abbr_global=(
  devnull  '> /dev/null 2>&1'
  awksum   "awk '{sum+=$NF{{field}}} END {print sum}'"
  awkave   "awk '{sum+=$NF{{field}}} END {print sum/NR}'"
)

_abbr_expand_space() {
  local word=${LBUFFER##*[[:space:]]}
  if [[ -n $word ]]; then
    if [[ $LBUFFER == $word && -n ${_abbr_cmd[$word]-} ]]; then
      LBUFFER=${_abbr_cmd[$word]}
    elif [[ -n ${_abbr_global[$word]-} ]]; then
      LBUFFER=${LBUFFER%$word}${_abbr_global[$word]}
    fi
  fi
  zle self-insert
}
zle -N _abbr_expand_space
bindkey ' '  _abbr_expand_space
bindkey -M isearch ' ' self-insert
