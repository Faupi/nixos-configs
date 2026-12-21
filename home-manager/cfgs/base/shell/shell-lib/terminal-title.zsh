autoload -Uz add-zsh-hook

# Restore hostname and working directory when returning to the prompt.
_term_title_precmd() {
	print -Pn '\e]0;%m:%~\a'
}

# Show the command while it is running.
_term_title_preexec() {
	printf '\e]0;%s\a' "$1"
}

add-zsh-hook precmd _term_title_precmd
add-zsh-hook preexec _term_title_preexec
