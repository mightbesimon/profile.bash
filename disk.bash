#! /bin/bash

function diskcheck
{
	[[ -z "$@" ]] && command du -sh -- * | sort -h && return
	[[ -z "$2" ]] && command du -sh -- "$1/*" | sort -h && return
	command du -sh -- "$@" | sort -h
}

function available
{
	df -k / | tail -1 | awk '{printf "%.2f GiB\n", $4/976562}'
}

function obsolete
{
	for extension in $(jq 'keys[]' ~/.${1:-vscode}/extensions/.obsolete)
	do
		echo ~/.${1:-vscode}/extensions/$extension/
		# echo ~/Library/Application\ Support/Code/CachedExtensionVSIXs/$extension
		# TODO fix
	done
	# sed 's/^{//; s/}$//; s/:true,\{0,1\}/\n/g; s/"//g' \
	# < ~/.${1:-vscode}/extensions/.obsolete \
	# | sed "s|.*|$HOME/.${1:-vscode}/extensions/&/|"

	# slower with jq
	# jq "keys[] | \"$HOME/.${1:-vscode}/extensions/\(.)/\"" ~/.${1:-vscode}/extensions/.obsolete
}

# function argpipe
# {
# 	# xargs -I {} $@ {}	# this is useless same as xargs
# }

function screenshots
{
	command ls ~/Desktop/ | grep -c '^Screen Shot'
}

function uptime
{
	local boot=$(sysctl -n kern.boottime | sed -E 's/.*\{ sec = ([0-9]+),.*/\1/')
	local elapsed=$(($(date +%s)-boot))
	log info boot time $GREEN$(date -r $boot '+%Y-%m-%d %H:%M:%S')
	echo $(( elapsed / 86400 ))d $(( elapsed % 86400 / 3600 ))h $(( elapsed % 3600 / 60 ))m $(( elapsed % 60 ))s
}

function filelast
{
	local now=$(date +%s)
	case $1 in
		-d) now=$(( now - $2 * 86400 )) ;;
		-h) now=$(( now - $2 * 3600  )) ;;
		-m) now=$(( now - $2 * 60    )) ;;
	esac

	find /System/Volumes/Data -type f \
	-newermt $(date -r $now ) -size +2M \
	-exec du -sh {} + 2>/dev/null \
	| sed 's/\/System\/Volumes\/Data//' \
	| sort -h | tail
}

function filesince
{
	echo $1
	find /System/Volumes/Data -type f \
	-newerBt "$1" -size +2M \
	-exec du -sh {} + 2>/dev/null \
	| sed 's/\/System\/Volumes\/Data//' \
	| sort -h | tail
}

function diskinfo
{
	log info available disk space $GREEN$(available)
	log info screenshots on desktop $GREEN$(screenshots)
	uptime
}

function diskcheck
{
	log info available disk space $GREEN$(available)

	section obsolete vscode extensions '~/.vscode/extensions/.obsolete'
	[[ $(cat ~/.vscode/extensions/.obsolete 2> /dev/null) ]] \
	&& command du -sh $(obsolete) | sort -h \
	|| log info missing '~/.vscode/extensions/.obsolete' file
	# obsolete | argpipe command du -sh | sort -h

	section obsolete cursor extensions '~/.cursor/extensions/.obsolete'
	[[ $(cat ~/.cursor/extensions/.obsolete 2> /dev/null) ]] \
	&& obsolete cursor | xargs command du -sh | sort -h \
	|| log info missing '~/.cursor/extensions/.obsolete' file

	section claude code versions
	command du -sh ~/.local/share/claude/versions/*

	section openai codex versions
	echo current:
	command du -sh ~/.codex/packages/standalone/releases/*
	echo pending updates:
	command du -sh ~/.codex/packages/app-server-daemon/releases/*

	# section '~/.cache'
	# command du -sh ~/.cache/* | sort -h

	# section pip3 cache info
	# pip3 cache info
	# pip3 cache list

	section npm and npx cache
	command du -sh ~/.npm/_cacache ~/.npm/_npx | sort -h

	section brew cleanup --dry-run
	brew cleanup --dry-run 2> /dev/null

	# section xcode
	# command du -sh ~/Library/Developer/* | sort -h

	section update files
	find ~/Library/Caches '~/Library/Application Support' -maxdepth 4 -size +20M \( -iname '*ShipIt*' -o -iname '*pending*' -o -iname '*update*' \) -exec du -sh {} + 2>/dev/null | grep -vE 'Crashpad|.log|.updaterId|.plist' | sort -h | tail

	# BOOT=$(sysctl -n kern.boottime | sed -E 's/.*\{ sec = ([0-9]+),.*/\1/' | xargs -I {} date -r {} '+%Y-%m-%d %H:%M:%S')

	section files created since last boot
	# find /System/Volumes/Data -type f -newerBt "$BOOT" -size +20M -exec stat -f '%z %N' {} + 2>/dev/null | sort -n | head -40 | awk '{s=$1; $1=""; printf "%.0f MB %s\n", s/1048576, $0}'
	sysctl -n kern.boottime \
	| sed -E 's/.*\{ sec = ([0-9]+),.*/\1/' \
	| xargs -I {} date -r {} '+%Y-%m-%d %H:%M:%S' \
	| xargs 'bash -c filesince "$@"' _
}

function cleanup
{
	local before=$(df -k / | tail -1 | awk '{printf "%d", $4}')
	log info 'available disk space (before)' $GREEN$(available)

	section npm cache verify
	npm cache verify

	section brew cleanup
	brew cleanup

	section obsolete vscode extensions '~/.vscode/extensions/.obsolete'
	[[ $(cat ~/.vscode/extensions/.obsolete 2> /dev/null) ]] \
	&& command du -sh $(obsolete) | sort -h \
	&& rmf $(obsolete) > /dev/null \
	&& > ~/.vscode/extensions/.obsolete \
	|| log info missing '~/.vscode/extensions/.obsolete' file

	section obsolete cursor extensions '~/.cursor/extensions/.obsolete'
	[[ $(cat ~/.cursor/extensions/.obsolete 2> /dev/null) ]] \
	&& command du -sh $(obsolete cursor) | sort -h \
	&& rmf $(obsolete cursor) > /dev/null \
	&& > ~/.cursor/extensions/.obsolete \
	|| log info missing '~/.cursor/extensions/.obsolete' file

	local after=$(df -k / | tail -1 | awk '{printf "%d", $4}')
	log info 'available disk space (after)' $GREEN$(available)
	echo disk space freed: $(( (before-after)/976 )) MiB
}


# back up all tabs
# osascript -e 'tell application "Safari" to get URL of tabs of windows' | tr ',' '\n' > ~/Desktop/all_safari_tabs_backup.txt
