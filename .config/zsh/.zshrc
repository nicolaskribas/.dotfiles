# --- Environment Variables ---
export EDITOR=nvim
export VISUAL=$EDITOR
export PAGER=less
READNULLCMD=$PAGER  # `< file` pages file in $PAGER instead of `more`
export GPG_TTY=$TTY # let gpg/pass curses pinentry find the current terminal (TTY/SSH fallback)
export LESS='--RAW-CONTROL-CHARS --use-color --ignore-case --incsearch --quit-if-one-screen --wordwrap --LONG-PROMPT --quit-on-intr --emouse=all --wheel-lines=3 --no-histdups --follow-name --exit-follow-on-close'
export SYSTEMD_LESS=$LESS
export MANPAGER='less --color=u+b' # underlined -> blue
export MANROFFOPT='-P -c'          # to get colors: man passes -c flag to grotty through groff (-P)
export MANOPT='--no-hyphenation'   # disable line-break hyphenation in man pages
export FZF_DEFAULT_COMMAND='fd --type=dir --type=file --type=symlink'
export FZF_DEFAULT_OPTS='--height=11 --reverse --info=inline-right --no-separator'
eval "$(dircolors -b)" # sets `LS_COLORS` variable used in `ls` and for completion

# --- Aliases ---
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -Iv'
alias ls='ls -v --group-directories-first --color=auto --hyperlink=auto' # version sort: dirs, then hidden, then uppercase, then lowercase; file2 before file10
alias la='ls -A'
alias ll='ls -alh'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias ss='ss --numeric --no-queues'
alias sudo='sudo '                 # expand command passed to sudo if it is an alias
alias watch='watch --color '       # same, but for watch
alias stdoutisatty='stdoutisatty ' # same, but for stdoutisatty
alias dots='git --git-dir="$HOME/.dotfiles.git" --work-tree="$HOME"'
alias -g H='| head'
alias -g T='| tail'
alias -g L='| less'
alias -g F='| fzf'

# --- Functions ---
ring() { print -n '\a' >$TTY; } # print bell character

man() { MANWIDTH=${MANWIDTH:-$((COLUMNS > 80 ? 80 : COLUMNS))} command man "$@"; } # limit man width to 80 columns

ssh-copy-current-terminfo() { infocmp -x | ssh "$@" -- 'tic -x -'; }

clip() {
	local data
	data=$(base64 --wrap=0) && print -rn -- $'\e]52;c;'$data$'\a' >$TTY
} # copy stdin to the terminal's clipboard (OSC 52)

# --- Misc ---
setopt extended_glob
setopt no_clobber
setopt clobber_empty # allow '>' to overwrite empty files while keeping no_clobber protection
setopt append_create # allow '>>' to create files, no_clobber otherwise refuses it
setopt interactive_comments
setopt magic_equal_subst # perform filename/tilde expansion after '=' in arguments (--out=~/file)
setopt numeric_glob_sort # sort numeric filenames naturally (file2 before file10)
setopt long_list_jobs    # show PIDs in job control notifications
setopt no_flow_control   # disable ^S/^Q XON/XOFF flow control in ZLE
setopt no_beep           # silence ZLE error bells (doesn't affect explicit ring)
setopt combining_chars   # render Unicode combining characters instead of <xxxx>

# --- Directories ---
DIRSTACKSIZE=20
setopt auto_pushd        # cd pushes the previous directory onto the stack, cd -<TAB> lists them
setopt pushd_ignore_dups # keep each directory once on the stack
setopt pushd_minus       # swap +/- so cd -1 is the previous directory (matching cd - and cdr 1)

autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
add-zsh-hook chpwd chpwd_recent_dirs # remember recent directories across shells, cdr <TAB> lists them
zstyle ':chpwd:*' recent-dirs-file "${XDG_STATE_HOME:-$HOME/.local/state}/zsh-recent-dirs"

# --- History ---
HISTSIZE=1000000
SAVEHIST=1000000
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zhistory"

setopt extended_history        # save command's start/elapsed time to history file
setopt inc_append_history_time # append commands to history file as they finish (to record elapsed time)
setopt hist_ignore_space       # don't save commands beginning with a space to the history file
setopt hist_reduce_blanks      # remove superfluous blanks from each command line
setopt hist_fcntl_lock         # use system call when locking history file, for performance
setopt hist_verify             # don't execute the command with history expansion right away
setopt hist_find_no_dups       # do not display duplicates of a line previously found, even if the duplicates are not contiguous

# --- Key Bindings ---
zmodload zsh/complist
bindkey -v    # use vi keymap
KEYTIMEOUT=1  # reduce time waited reading multi-character key bindings (fixes escape delay when exiting insert mode)
WORDCHARS='_' # match neovim's iskeyword ([A-Za-z0-9_]) so ^w stops at path/flag separators

bindkey -M viins '^?' backward-delete-char # backspace, this is mapped to vi-backward-delete-char by default
bindkey -M viins '^h' backward-delete-char # this is mapped to vi-backward-delete-char by default
bindkey -M viins '^w' backward-kill-word   # this is mapped to vi-backward-kill-word by default
bindkey -M viins '^u' backward-kill-line   # this is mapped to vi-kill-line by default
bindkey -M viins '^q' push-line-or-edit    # stash current line for next prompt, or pull PS2 into PS1
bindkey -M vicmd '^q' push-line-or-edit
bindkey -M viins ' ' magic-space           # expand history references (!!, !$) inline on space

autoload -Uz up-line-or-beginning-search && zle -N up-line-or-beginning-search
autoload -Uz down-line-or-beginning-search && zle -N down-line-or-beginning-search

if [[ -n "${terminfo[kcuu1]}" ]]; then # up
	bindkey -M viins "${terminfo[kcuu1]}" up-line-or-beginning-search
	bindkey -M vicmd "${terminfo[kcuu1]}" up-line-or-beginning-search
fi

if [[ -n "${terminfo[kcud1]}" ]]; then # down
	bindkey -M viins "${terminfo[kcud1]}" down-line-or-beginning-search
	bindkey -M vicmd "${terminfo[kcud1]}" down-line-or-beginning-search
fi

if [[ -n "${terminfo[kcub1]}" ]]; then # left
	bindkey -M viins "${terminfo[kcub1]}" backward-char
fi

if [[ -n "${terminfo[kcuf1]}" ]]; then # right
	bindkey -M viins "${terminfo[kcuf1]}" forward-char
fi

if [[ -n "${terminfo[kLFT5]}" ]]; then # ctrl-left
	bindkey -M viins "${terminfo[kLFT5]}" backward-word
	bindkey -M vicmd "${terminfo[kLFT5]}" backward-word
fi

if [[ -n "${terminfo[kRIT5]}" ]]; then # ctrl-right
	bindkey -M viins "${terminfo[kRIT5]}" forward-word
	bindkey -M vicmd "${terminfo[kRIT5]}" forward-word
fi

if [[ -n "${terminfo[kcbt]}" ]]; then # shift-tab
	bindkey -M viins "${terminfo[kcbt]}" reverse-menu-complete
	bindkey -M menuselect "${terminfo[kcbt]}" reverse-menu-complete
fi

if [[ -n "${terminfo[khome]}" ]]; then # home
	bindkey -M viins "${terminfo[khome]}" vi-beginning-of-line
	bindkey -M vicmd "${terminfo[khome]}" vi-beginning-of-line
fi

if [[ -n "${terminfo[kend]}" ]]; then # end
	bindkey -M viins "${terminfo[kend]}" vi-end-of-line
	bindkey -M vicmd "${terminfo[kend]}" vi-end-of-line
fi

if [[ -n "${terminfo[kich1]}" ]]; then # insert
	bindkey -M viins "${terminfo[kich1]}" overwrite-mode
	bindkey -M vicmd "${terminfo[kich1]}" vi-insert
fi

if [[ -n "${terminfo[kdch1]}" ]]; then # delete
	bindkey -M viins "${terminfo[kdch1]}" delete-char
	bindkey -M vicmd "${terminfo[kdch1]}" vi-delete-char
fi

if [[ -n "${terminfo[kpp]}" ]]; then # page up
	bindkey -M viins "${terminfo[kpp]}" beginning-of-buffer-or-history
	bindkey -M vicmd "${terminfo[kpp]}" beginning-of-buffer-or-history
fi

if [[ -n "${terminfo[knp]}" ]]; then # page down
	bindkey -M viins "${terminfo[knp]}" end-of-buffer-or-history
	bindkey -M vicmd "${terminfo[knp]}" end-of-buffer-or-history
fi

# completion menu
bindkey -M menuselect '^[' vi-cmd-mode                   # esc: keep the selection and go to normal mode (unbound, it waited for and swallowed the next key)
bindkey -M menuselect '^y' accept-line                   # accept the match (like enter, doesn't run the command)
bindkey -M menuselect '^e' send-break                    # cancel, restoring the command line from before the menu
bindkey -M menuselect '^o' accept-and-infer-next-history # accept directory and immediately open menu inside it
bindkey -M menuselect '^ ' accept-and-menu-complete      # insert match and stay in menu to pick more items

autoload -Uz edit-command-line && zle -N edit-command-line
bindkey -M vicmd '^v' edit-command-line

(($+aliases[run-help])) && unalias run-help # zsh defines `alias run-help=man` by default, which shadows the function
autoload -Uz -- run-help ${^fpath}/run-help-^*.zwc(N-.:t)
alias help='run-help'
bindkey -M vicmd 'K' run-help # open help/manpage for command under buffer (like neovim's K)

autoload -Uz bracketed-paste-url-magic && zle -N bracketed-paste bracketed-paste-url-magic # quote pasted URLs
autoload -Uz url-quote-magic && zle -N self-insert url-quote-magic                         # quote URL characters (? & ...) as they are typed

# yanks also go to the clipboard
vi-yank() { zle .vi-yank && print -rn -- $CUTBUFFER | clip; }
vi-yank-eol() { zle .vi-yank-eol && print -rn -- $CUTBUFFER | clip; }
zle -N vi-yank
zle -N vi-yank-eol
bindkey -M vicmd 'Y' vi-yank-eol # yank to end of line, like neovim's Y
bindkey -M visual 'Y' vi-yank

# --- Completion ---
setopt no_list_ambiguous # in a single tab press: insert unambiguous prefix then show comp list
setopt complete_in_word  # do not jump to end of the word before completing
setopt always_to_end     # move cursor to end of word after full completion inside a word
setopt list_packed       # pack the completion list by using columns with different widths

autoload -Uz compinit
() {
	if [[ -s $1(#qNmh-24) ]]; then
		compinit -C -d "$1"
	else
		compinit -d "$1" && touch "$1" && zcompile -UR "$1"
	fi
} "${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump"
zstyle ':completion:*' completer _complete _ignored _approximate
zstyle ':completion:*:approximate*:*' original true # always offer original word alongside typo corrections
zstyle -e ':completion:*:(approximate|correct):*' max-errors 'reply=("$(( ($#PREFIX+$#SUFFIX)/3 > 2 ? 2 : ($#PREFIX+$#SUFFIX)/3 )) numeric")'
zstyle ':completion:*' menu select                # select on the second tab
zstyle ':completion:*:*:kill:*' menu yes select   # select on the first tab: pick a process
zstyle ':completion:*:*:kill:*' force-list always # always show process table even with one match
zstyle ':completion:*:*:*:*:processes' command 'ps -u $EUID -o pid,tty,stat,args -ww'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:*:*:*:directory-stack' menu yes select # select on the first tab: cd -<TAB> picks a stack entry
zstyle ':completion:*:*:cdr:*:*' menu yes select              # select on the first tab: cdr <TAB> picks a recent directory
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:cd:*' ignore-parents parent pwd                             # cd ../<TAB> omits current directory
zstyle ':completion:*:manuals' separate-sections true                             # group man pages by section
zstyle ':completion:*:manuals.*' insert-sections true                             # insert section number when completing a section-grouped page
zstyle ':completion:*' select-prompt '%F{yellow}%M%f'                             # position in the menu (match/total) when it doesn't fit the screen
zstyle ':completion:*' matcher-list '' 'm:{[:lower:]}={[:upper:]}' '+l:|=* r:|=*' # exact, then smart-case, then substring completion
zstyle ':completion:*:default' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zcompcache"
zstyle ':completion:*' group-name ''                                      # group completions by type
zstyle ':completion:*:descriptions' format '%F{green}completing %B%d%b%f' # print groups type
zstyle ':completion:*:corrections' format '%F{yellow}%d (errors: %e)%f'   # _approximate and ^Xc (_correct_word) typo correction
zstyle ':completion:*:messages' format '%F{yellow}%d%f'
zstyle ':completion:*:warnings' format '%F{red}No matches for%f %d'
zstyle ':completion:*:functions' ignored-patterns '_*'
zstyle ':completion:*' single-ignored show        # display a lone ignored match without auto-inserting it
zstyle ':completion:*' special-dirs true          # complete . and .. (e.g. cd ..<TAB> -> cd ../)
zstyle ':completion:*' squeeze-slashes true       # treat // as / instead of /*/
zstyle ':completion:*:*:*:*:commands' rehash true # automatically rehash $PATH when completing commands
zstyle ':completion:*' list-dirs-first true       # match ls --group-directories-first
zstyle ':completion:*:(rm|kill|diff):*' ignore-line other           # omit arguments already on the command line
zstyle ':completion:*:*:-subscript-:*' tag-order indexes parameters # complete array indexes before variable names

# --- Cursor and Application Mode ---
_zle_line_init() {
	((${+terminfo[smkx]})) && echoti smkx >$TTY # enable terminal application mode
	print -n '\e[5 q' >$TTY                     # starts with a blinking beam
}

# disable terminal application mode
_zle_line_finish() { ((${+terminfo[rmkx]})) && echoti rmkx >$TTY; }

_zle_keymap_select() {
	case $KEYMAP in
	vicmd) print -n '\e[1 q' >$TTY ;; # go to a blinking block when in vicmd (visual mode keeps KEYMAP=vicmd)
	*) print -n '\e[5 q' >$TTY ;;     # beam again when back to viins mode
	esac
}

autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-init _zle_line_init
add-zle-hook-widget line-finish _zle_line_finish
add-zle-hook-widget keymap-select _zle_keymap_select

# --- Prompt ---
autoload -Uz vcs_info

zstyle ':vcs_info:*' enable git # enable only git
zstyle ':vcs_info:*' check-for-changes true
zstyle ':vcs_info:*' stagedstr '%F{green}+%f'
zstyle ':vcs_info:*' unstagedstr '%F{red}!%f'
zstyle ':vcs_info:*' formats ' [%B%b%%b%c%u]'
zstyle ':vcs_info:*' actionformats ' [%F{yellow}%a%f|%B%b%%b%c%u]'

setopt prompt_subst      # '%' in git branch names isn't escaped (rare)
setopt transient_rprompt # remove RPROMPT from past lines, the terminal can't realign them on resize and they wrap to a new line when shrinking
ZLE_RPROMPT_INDENT=0     # align RPROMPT flush with the right edge of the terminal

PROMPT='%n@%B%m%b %F{blue}%B%4~%b%f${vcs_info_msg_0_} %# ' # username, hostname, cwd, and git info

# %(1l. .) prepends a space only when preceding segments printed at least 1 char
RPROMPT='%(1j.%B&%b%F{blue}%j%f.)'                                  # number of background jobs
RPROMPT+='${_exec_timer_formatted:+%(1l. .)$_exec_timer_formatted}' # elapsed time
RPROMPT+='%(?..%(1l. .)%B?%b%F{red}%?${_exit_signal}%f)'            # return code, plus signal name when one killed the command (130|INT)

PROMPT=$'%{\e]133;P;k=i\a%}'${PROMPT}$'%{\e]133;B\a%}'   # mark primary prompt start/end
PROMPT2=$'%{\e]133;P;k=s\a%}'${PROMPT2}$'%{\e]133;B\a%}' # mark secondary prompt start/end (OSC-133;P;k=s/B)
RPROMPT=$'%{\e]133;P;k=r\a%}'${RPROMPT}$'%{\e]133;B\a%}' # mark right prompt start/end (OSC-133;P;k=r)

zmodload zsh/datetime zsh/system

_restore_default_cursor_shape() { print -n '\e[0 q' >$TTY; }

_set_window_title_exec() { print -rn -- $'\e]2;'"${(V)1}"$'\a' >$TTY; }

_start_exec_timer() { _exec_start_time=$EPOCHREALTIME; }

_mark_command_start() {
	print -n '\e]133;C\a' >$TTY # emit an OSC-133;C sequence
	_last_mark=C
}

_mark_command_end() {
	local command_status=$?

	[[ "$_last_mark" == A ]] && print -n '\e]133;D\a' >$TTY                     # emit an OSC-133;D sequence
	[[ "$_last_mark" == C ]] && print -n '\e]133;D;'${command_status}'\a' >$TTY # emit an OSC-133;D sequence

	print -n '\e]133;A;cl=line\a' >$TTY
	_last_mark=A
}

_set_exit_signal() {
	local status_code=$? sig
	_exit_signal=''
	if ((status_code > 128)); then
		sig=$(kill -l $status_code) # kill -l over $signals (whose indices don't match RT signals)
		[[ $sig != $status_code ]] && _exit_signal="|$sig"
	fi
}

_stop_exec_timer() {
	[[ ! -v _exec_start_time ]] && return # keep last command's elapsed time on empty enter (matches $?)

	_exec_timer_formatted='' # clear prompt timer string

	# consume start time to calculate elapsed time
	local -i elapsed=$((EPOCHREALTIME - _exec_start_time))
	unset _exec_start_time

	((elapsed < 1)) && return # don't show times under one second

	local -i d=$((elapsed / 60 / 60 / 24))
	local -i h=$((elapsed / 60 / 60 % 24))
	local -i m=$((elapsed / 60 % 60))
	local -i s=$((elapsed % 60))

	local format
	if ((d)); then
		format=${d}d${h}h
	elif ((h)); then
		format=${h}h${m}m
	elif ((m)); then
		format=${m}m${s}s
	else
		format=${s}s
	fi

	_exec_timer_formatted='%B~%b%F{yellow}'$format'%f'
}

_set_window_title_prompt() { print -nP '\e]2;%n@%m%#\a' >$TTY; }

_report_cwd() {
	emulate -L zsh -o no_multibyte -o extended_glob
	local MATCH MBEGIN MEND
	print -rn -- $'\e]7;file://'$HOST${PWD//(#m)[^a-zA-Z0-9\/_.~-]/%${(l:2::0:)$(([##16]#MATCH))}}$'\a' >$TTY
}

_vcs_info_start() {
	_vcs_info_cancel
	[[ -o zle ]] || { vcs_info; return; }

	exec {_vcs_info_fd}< <(GIT_OPTIONAL_LOCKS=0 vcs_info; print -r -- "$vcs_info_msg_0_") || return
	_vcs_info_pid=$sysparams[procsubstpid]
	zle -F $_vcs_info_fd _vcs_info_done || _vcs_info_cancel
}

_vcs_info_done() {
	local fd=$1 info
	if IFS= read -r -u $fd info && [[ $info != "$vcs_info_msg_0_" ]]; then
		vcs_info_msg_0_=$info
		zle .reset-prompt
	fi

	zle -F $fd
	exec {fd}<&-
	unset _vcs_info_fd _vcs_info_pid
}

_vcs_info_cancel() {
	[[ ! -v _vcs_info_fd ]] && return

	zle -F $_vcs_info_fd 2>/dev/null
	exec {_vcs_info_fd}<&-
	((_vcs_info_pid > 1)) && kill -- -$_vcs_info_pid $_vcs_info_pid 2>/dev/null # kill process group (subshell + git), or pid
	unset _vcs_info_fd _vcs_info_pid
}

_vcs_info_clear() { vcs_info_msg_0_=''; }

add-zsh-hook chpwd _vcs_info_clear
add-zsh-hook preexec _vcs_info_cancel
add-zsh-hook preexec _restore_default_cursor_shape
add-zsh-hook preexec _set_window_title_exec
add-zsh-hook preexec _start_exec_timer
add-zsh-hook preexec _mark_command_start
add-zsh-hook precmd _set_exit_signal
add-zsh-hook precmd _stop_exec_timer
add-zsh-hook precmd _set_window_title_prompt
add-zsh-hook precmd _vcs_info_start
add-zsh-hook precmd _mark_command_end # zsh hands every precmd hook the command's $?, emit OSC-133;D/A right before PROMPT
add-zsh-hook precmd _report_cwd
add-zsh-hook precmd ring
add-zsh-hook zshexit _vcs_info_cancel

# --- Plugins ---
FZF_CTRL_T_COMMAND='fd --hidden --type=dir --type=file --type=symlink'
FZF_ALT_C_COMMAND='fd --hidden --type=dir'
source /usr/share/fzf/key-bindings.zsh # set <C-R>, <C-T> and <A-C> bindings that use fzf for selecting things
bindkey -M vicmd '^r' redo             # this is the default, but the fzf plugin changes it, so we change it back

# syntax highlighting plugin, should be sourced at the end
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red'
ZSH_HIGHLIGHT_STYLES[reserved-word]='bold'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=blue'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=cyan,underline'
ZSH_HIGHLIGHT_STYLES[commandseparator]='bold'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='bold'
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]='bold'
ZSH_HIGHLIGHT_STYLES[arithmetic-expansion]='fg=15,bold'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=15'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]='fg=15,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=green'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=green'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=green'
ZSH_HIGHLIGHT_STYLES[rc-quote]='fg=blue'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=blue'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg=blue'
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]='fg=blue'
ZSH_HIGHLIGHT_STYLES[redirection]='bold'
ZSH_HIGHLIGHT_STYLES[comment]='fg=white,italic' # italic is ignored in zsh 5.9.2, will activate natively in zsh 5.10
ZSH_HIGHLIGHT_STYLES[arg0]='fg=cyan'
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
