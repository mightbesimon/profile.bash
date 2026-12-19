#! /bin/bash

################################################################
#######                    overrides                     #######
################################################################
function _pip_subcommand
{
	case $2 in
		info)
			command $1 show ${@:3} 2> /dev/null || log warn $3 not installed
			echo install --dry-run results for ${@:3}
			command $1 install --dry-run ${@:3} | sed -n \
			-e "s/^Requirement already satisfied: \([^ >=(]*\).* (\([0-9][^)]*\)).*/${GREEN}✓$RESET has: $GREEN\1$RESET=$BLUE\2$RESET/p" \
			-e 's/^Would install //p' | sed -E \
			-e "s/([^ ]+)-([0-9][^ ]*)/\n${RED}needs$RESET: $YELLOW\1$RESET=$BLUE\2$RESET/g" \
			-e 's/^\n//'
			;;
		tree) command pipdeptree ${@:3} ;;
		'') log info $(command $1 list | wc -l) packages installed ;;
		*) command $1 ${@:2} ;;
	esac
}
function pip3
{
	[[ $VENV ]] && log warn venv detected, check global or venv \
				|| log debug this is the global pip3
	_pip_subcommand pip3 "$@"

}
function pip
{
	! command which pip &> /dev/null \
	&& log warn not inside virtual environment, use ${BLUE}pip3 \
	&& return
	_pip_subcommand pip "$@"
}

################################################################
#######                   completions                    #######
################################################################
function _pip_completion
{
	COMP_WORDS="$1" COMP_CWORD=$COMP_CWORD PIP_AUTO_COMPLETE=1 command ${COMP_WORDS[0]} 2> /dev/null
}

function _pip_extended
{
	local subcommands='info tree'
	COMPREPLY=( $(_pip_completion "${COMP_WORDS[*]}") )

	(( COMP_CWORD == 1 )) && command which $1 &> /dev/null \
	&& COMPREPLY+=( $(compgen -W "$subcommands" -- $2) ) \
	&& return

	case ${COMP_WORDS[1]} in
		info) COMPREPLY+=( $(_pip_completion "$1 show $2") ) ;;	# use installed package name
	esac
}

complete -F _pip_extended pip3 pip -o bashdefault -o default
