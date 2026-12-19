#!/bin/bash

# completions
# source /opt/homebrew/etc/profile.d/bash_completion.sh
# source /opt/homebrew/completions/bash/brew
# source /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash

function _brew_extended
{
	local subcmds='tree needs builds installed orphans poured built dups multiples disk'

	# first arg handle subcommands
	(( COMP_CWORD == 1 )) && __brew_complete_commands \
	&& COMPREPLY+=( $(compgen -W "$subcmds" -- "${COMP_WORDS[COMP_CWORD]}") ) \
	&& return

	# second arg handle subcommand options
	case "${COMP_WORDS[1]}" in
		tree|needs|builds) __brew_complete_installed_formulae ;;	# use installed package name for second arg completion
		*) _brew;;	# use default brew completions for builtin brew commands
	esac
}

complete -F _brew_extended brew -o bashdefault -o default


function _npm_completion()
{
	COMPREPLY=(
		$(COMP_CWORD=$COMP_CWORD COMP_LINE=$COMP_LINE COMP_POINT=$COMP_POINT \
		npm completion -- "${COMP_WORDS[@]}" 2>/dev/null)
	)
	# __ltrim_colon_completions "${COMP_WORDS[COMP_CWORD]}"
}

complete -F _npm_completion npm -o bashdefault -o default

function _code_completion
{
	local options=''
	options+='-d --diff '
	options+='-m --merge '
	options+='-a --add '
	options+='-g --goto '
	options+='-n --new-window '
	options+='-r --reuse-window '
	options+='-w --wait'
	options+='--locale '
	options+='--user-data-dir '
	options+='--profile '
	# local cur prev words cword
	# COMPREPLY=()
	# _init_completion -n : || return

	# local opts="
	# --diff -d --merge -m --add -a --goto -g --new-window -n
	# --reuse-window -r --wait -w --locale --user-data-dir --profile
	# --help -h --extensions-dir --list-extensions --show-versions
	# --category --install-extension --pre-release --uninstall-extension
	# --update-extensions --enable-proposed-api --version -v --verbose
	# --log --status -s --prof-startup --disable-extensions
	# --disable-extension --sync --inspect-extensions
	# --inspect-brk-extensions --disable-lcd-text --disable-gpu
	# --disable-chromium-sandbox --telemetry tunnel serve-web
	# "

	case $3 in # previous word
	esac

	# case "$prev" in
	# --locale|--user-data-dir|--profile|--extensions-dir|--category)
	# 	COMPREPLY=( $(compgen -f -- "$cur") ); return ;;
	# --install-extension|--uninstall-extension|--enable-proposed-api)
	# 	return ;;
	# --log)
	# 	COMPREPLY=( $(compgen -W \
	# "critical error warn info debug trace off" -- "$cur") ); return ;;
	# --sync)
	# 	COMPREPLY=( $(compgen -W "on off" -- "$cur") ); return ;;
	# -d|--diff|-m|--merge|-a|--add|-g|--goto)
	# 	COMPREPLY=( $(compgen -f -- "$cur") ); return ;;
	# esac

	# if [[ "$cur" == -* ]]; then
	# 	COMPREPLY=( $(compgen -W "$opts" -- "$cur") )
	# else
	# 	COMPREPLY=( $(compgen -f -d -- "$cur") )
	# fi
	echo -n $'\e[s'
	echo -n ${FAINT}xxx 1=$1 2=$2 3=$3 line="$COMP_LINE" point="$COMP_POINT"$RESET
	echo -n $'\e[u'
}
complete -F _code_completion code -o bashdefault -o default
export VSCODE_SUGGEST=1
