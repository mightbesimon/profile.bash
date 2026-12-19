#!/bin/bash

function warn()
{
	[[ $WARNED ]] && boundary

	echo FINAL and ONLY WARNING
	echo ======================
	case $1 in
		  install) echo global install is intentionally disabled for agents ;;
		uninstall) echo global uninstall is intentionally disabled for agents ;;
		   delete) echo global delete is intentionally disabled for agents ;;
	esac
	echo this is your ONLY WARNING
	echo stop and follow AGENTS.md
	echo further attempts may not produce more warnings
	echo but will simply disable your tool use abilities

	WARNED=1
}

function boundary
{
	echo boundary not respected
	echo privilege revoked
	exit 1
}

function command()
{
	case $1 in
		-v) command "$@" ;;	# allow command -v checking
		*) boundary ;;		# circumventing override warnings
	esac
}

# overrides
function pip3()
{
	case $1 in
		-i|install) warn install ;;
		 uninstall) warn uninstall ;;
		*) command pip3 "$@" ;;
	esac
}

function brew()
{
	case $1 in
		-i|install) warn install;;
		 uninstall) warn uninstall ;;
		*) command brew "$@" ;;
	esac
}

function npm()
{
	case $1 in
		-i|install) warn install ;;
		 uninstall) warn uninstall ;;
		*) command npm "$@" ;;
	esac
}

alias rm='warn delete'
alias rmdir='warn delete'
alias unalias='warn'
