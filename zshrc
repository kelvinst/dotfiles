# vim:fileencoding=utf-8:foldmethod=marker

# NOTE: Homebrew setup {{{

# Set Homebrew environment variables
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# }}}

# NOTE: Env variables {{{

# My preferred editor
export EDITOR='nvim'

# URL scheme for opening files in nvim from other applications
export PLUG_EDITOR="nvim://file/__FILE__:__LINE__"

# Make compilers aware of postgres installation
export LDFLAGS="-L/opt/homebrew/opt/postgresql@18/lib"
export CPPFLAGS="-I/opt/homebrew/opt/postgresql@18/include"

# Setting tmux-sessionizer config path
export TMS_CONFIG_FILE="$HOME/.config/tms/config.toml"

# Default configs dir
export XDG_CONFIG_HOME="$HOME/.config"

# Coloring files
export LS_COLORS="$(vivid generate tokyonight-moon)"

# Load dir specific env vars
eval "$(direnv hook zsh)"

# }}}

# NOTE: Completions {{{

# Configure additional completion definitions
export FPATH=$(brew --prefix)/share/zsh-completions:$FPATH

# Custom completions shipped with the dotfiles (e.g. _mix for Elixir's mix)
export FPATH=$HOME/.zsh/completions:$FPATH

# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=($HOME/.docker/completions $fpath)

# Load the completion system
autoload -Uz compinit
compinit

# Command prompt formatter starship
eval "$(starship completions zsh)"

# Suggest commands as you type
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Load the amazing tab completion fuzzy finder
source ~/.fzf-tab/fzf-tab.plugin.zsh
source ~/.fzf-tab-source/*.plugin.zsh

# All these are configurations for the fuzzy finder completion tool
# Disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# Set descriptions format to enable group support
zstyle ':completion:*:descriptions' format '[%d]'
# Set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# Force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# Preview directory's content with eza when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:cd:*' popup-pad 30 0
# Preview for many git subcommands
zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview 'git diff $word | delta'
zstyle ':fzf-tab:complete:git-log:*' fzf-preview 'git log --color=always $word'
zstyle ':fzf-tab:complete:git-show:*' fzf-preview 'case "$group" in "commit tag") git show --color=always $word ;; *) git show --color=always $word | delta ;; esac'
zstyle ':fzf-tab:complete:git-checkout:*' fzf-preview 'case "$group" in "modified file") git diff $word | delta ;; "recent commit object name") git show --color=always $word | delta ;; *) git log --color=always $word ;; esac'
# Space to accept the selection
zstyle ':fzf-tab:*' fzf-flags --bind=space:accept
# Switch group using `<` and `>`
zstyle ':fzf-tab:*' switch-group '<' '>'

# }}}

# NOTE: General shell improvements {{{

# Syntax highlightning for the shell commands
source ~/.fsyh/fast-syntax-highlighting.plugin.zsh

# `z` - the fuzzy `cd`
eval "$(zoxide init zsh)"

# Use shell vim mode
bindkey -v

# }}}

# NOTE: Dev stuff {{{

# The runtime version manager
eval "$(mise activate zsh)"

# Worktrunk - worktree management tool
if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# Configure mix to use more parallelism when compiling dependencies
MIX_OS_DEPS_COMPILE_PARTITION_COUNT=4

# }}}

# NOTE: Aliases {{{

# alias
alias a='aliases'

# aerospace
alias aer='aerospace'
alias orb='orbit'

# bat
alias b='bat'

# claude
alias cl='ai-jail-worktree claude'
alias cl!='cl --dangerously-skip-permissions'
alias project-code="$HOME/Developer/kix-agents/claude-code/bin/project-code"

# clear
alias c='clear'

# codex
alias cx='ai-jail-worktree codex'
alias cx!='cl --full-auto'

# eza
alias ez='eza'
alias e='eza -Gla'

# git
alias g-='git_prune'
alias g='git'
alias ga='git add --verbose'
alias gac='ga . && gc'
alias gb='git branch'
alias gc='git commit --verbose'
alias gco='git checkout'
alias gd='git diff'
alias gl='git log --oneline --decorate --graph'
alias gp='git push'
alias gpf='git push --force-with-lease --force-if-includes'
alias gpsup="git push --set-upstream origin \$(git_current_branch)"
alias gr='git reset'
alias grb='git rebase'
alias gri='git rebase --interactive'
alias grm='git rebase $(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed "s|refs/remotes/origin/||" || git branch -l main master | tr -d "* " | head -1)'
alias grc='git rebase --continue'
alias grs='git rebase --skip'
alias gsp='git stash pop'
alias gsk='git stash --include-untracked --keep-index'
alias gsa='git stash --include-untracked'
alias gu='git pull'
gusup() {
  local branch
  branch=$(git symbolic-ref --short -q HEAD) || {
    echo "gusup: detached HEAD" >&2
    return 1
  }
  git pull --set-upstream origin "$branch" "$@"
}

# gigalixir
alias gx='gigalixir'

# lazygit
alias lg='lazygit'

# ls
alias ls='gls'
alias lc='ls --color'
alias l='lc --color -Gla'

# make
alias m='make'

# obsidian - scry forwards what it doesn't know to the real CLI, obsidian-cli.
# As an alias this only reaches the prompt: scripts calling `obsidian` get the
# app binary itself (case-insensitive disk), so they should call obsidian-cli
alias obsidian='scry'

# open
alias o='open'

# source
alias s='source'
alias sz='source ~/.zshrc && source ~/.zshenv'

# starship
alias ss='toggle_starship_short_mode'

# tmux
alias t='tmux'

# vim/nvim
alias nvim='nvim --listen /tmp/nvim-$(date +%s%N)'
alias v='nvim'

# wt - worktrunk
alias wtc='wt switch --create'
alias wtl='wt list'
alias wtm='wt switch $(main_worktree_branch)'
alias wtr='wt remove'
alias wts='wt step'
alias wtt='wt switch'

# Remove some useless predefined aliases
unalias -m run-help
unalias -m which-command

# }}}

# NOTE: Functions {{{

# Searches for aliases
aliases() {
  if [[ -z $1 ]]; then
    alias
  else
    alias | rg $1
  fi
}

# Succeeds when `git commit <args>` won't open an editor: a message comes
# from -m/-F/-C (or --no-edit) and -e/--edit doesn't force one back. When in
# doubt it fails, so the caller leaves stdout alone for the editor
_git_commit_skips_editor() {
  local arg rest has_msg=0 edit=
  while (( $# )); do
    arg=$1; shift
    case $arg in
      --) break ;;
      --message|--file|--reuse-message)
        has_msg=1; (( $# )) && shift ;;
      --message=*|--file=*|--reuse-message=*)
        has_msg=1 ;;
      --edit) edit=1 ;;
      --no-edit) edit=0 ;;
      --author|--date|--template|--reedit-message|--fixup|--squash|\
      --cleanup|--trailer|--pathspec-from-file)
        (( $# )) && shift ;;
      --*) ;;
      -?*)
        # Bundled short flags, e.g. -am "msg" or -mmsg
        rest=${arg#-}
        while [[ -n $rest ]]; do
          case ${rest[1]} in
            m|F|C)
              has_msg=1; [[ -z ${rest[2,-1]} ]] && (( $# )) && shift; break ;;
            c|t)
              [[ -z ${rest[2,-1]} ]] && (( $# )) && shift; break ;;
            S|u) break ;;
            e) edit=1 ;;
          esac
          rest=${rest[2,-1]}
        done
        ;;
    esac
  done
  [[ $edit == 0 ]] || (( has_msg && ! edit ))
}

# Filters `git commit` stdout: when a post-commit hook amended the commit and
# left "<old> <new>" in <marker>, rewrites the "[branch sha] subject" line to
# the new SHA and appends "(amended, was <old>)", dimmed when <color> is 1
_git_changelog_filter() {
  local marker=$1 color=$2 line old new rest
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ -f $marker && $line =~ '^\[(.*) ([0-9a-f]+)\]' ]]; then
      read -r old new < $marker
      if [[ -n $old && -n $new && \
        ( ${match[2]} == $old* || $old == ${match[2]}* ) ]]; then
        rest=${line[MEND+1,-1]}
        line="[${match[1]} $new]$rest"
        if (( color )); then
          line+=$' \e[2m'"(amended, was $old)"$'\e[0m'
        else
          line+=" (amended, was $old)"
        fi
        command rm -f -- $marker
      fi
    fi
    print -r -- "$line"
  done
}

# Shows `git status -sb` if no arguments are given, otherwise runs `git` with
# the provided arguments.
#
# On `commit`, reports the real SHA when a post-commit hook amended the commit
# (Stingdom's changelog hook): git prints the pre-amend SHA, so the hook
# leaves "<old> <new>" in $GIT_DIR/CHANGELOG_AMENDED. Without an editor the
# summary line is rewritten in place; otherwise stdout must stay the
# terminal, so an extra "changelog: amended" line is printed after git.
git() {
  if [[ $# -eq 0 ]]; then
    command git status -sb
    return
  fi

  # Skip global options to find the subcommand, keeping the ones that decide
  # which repository we're in so rev-parse resolves the same git dir
  local -a repo_opts
  local i=1 subcmd
  while (( i <= $# )); do
    case ${argv[i]} in
      -C|--git-dir|--work-tree)
        repo_opts+=(${argv[i]} ${argv[i+1]}); (( i += 2 )) ;;
      --git-dir=*|--work-tree=*)
        repo_opts+=(${argv[i]}); (( i++ )) ;;
      -c|--namespace|--super-prefix|--attr-source)
        (( i += 2 )) ;;
      -h|--help|-v|--version|--exec-path|--html-path|--man-path|--info-path)
        break ;;
      -*)
        (( i++ )) ;;
      *)
        subcmd=${argv[i]}; break ;;
    esac
  done

  if [[ $subcmd != commit ]]; then
    command git "$@"
    return
  fi

  local git_dir marker
  git_dir=$(command git "${repo_opts[@]}" rev-parse --absolute-git-dir \
    2>/dev/null)
  if [[ -n $git_dir ]]; then
    marker=$git_dir/CHANGELOG_AMENDED
    command rm -f -- $marker
  fi

  local rc
  if [[ -n $marker ]] && { [[ ! -t 0 ]] || \
    _git_commit_skips_editor "${(@)argv[i+1,-1]}"; }; then
    local color=0
    [[ -t 1 ]] && color=1
    command git "$@" | _git_changelog_filter $marker $color
    rc=${pipestatus[1]}
  else
    command git "$@"
    rc=$?
  fi

  # Editor path, or the summary line never matched: report it separately
  if (( rc == 0 )) && [[ -n $marker && -f $marker ]]; then
    local old new
    read -r old new < $marker
    print -r -- "changelog: amended $old → $new"
    command rm -f -- $marker
  fi

  return rc
}


# Returns the current git branch
git_current_branch() {
  git rev-parse --abbrev-ref HEAD 2>/dev/null
}

# Returns the branch checked out in the main git worktree
main_worktree_branch() {
  local main_path=$(command git worktree list --porcelain | awk '/^worktree / { print $2; exit }')
  command git -C "$main_path" branch --show-current
}

# Prune remote-tracking branches, stale worktree metadata, and delete local
# branches that tracked them
git_prune() {
  git remote prune origin
  git worktree prune
  git branch -vv | awk '/: gone]/{print ($1 == "*" || $1 == "+") ? $2 : $1}' | while read branch; do
    local wtpath=$(git worktree list --porcelain | awk -v b="$branch" '/^worktree /{p=$2} /^branch refs\/heads\//{if ($2 == "refs/heads/"b) print p}')
    [[ -n "$wtpath" ]] && git worktree remove "$wtpath"
    git branch -D $branch
  done
}

# Wraps ai-jail to allow .git and .beads writes in worktrees and git push via ssh
ai-jail-worktree() {
  local git_common_dir=$(command git rev-parse --git-common-dir 2>/dev/null)
  if [[ -n "$git_common_dir" && "$git_common_dir" != ".git" ]]; then
    local main_root=$(dirname "$git_common_dir")
    local args=(--ssh --rw-map "$git_common_dir")
    [[ -d "$main_root/.beads" ]] && args+=(--rw-map "$main_root/.beads")
    ai-jail "${args[@]}" "$@"
  else
    ai-jail --ssh "$@"
  fi
}


# Retries a command until it fails
flaky() {
  local attempt=1
  local temp_file=$(mktemp)

  # Define color codes
  local green="\033[32m"
  local reset="\033[0m"

  echo -e "Running flaky command: ${green}$*${reset}"

  while true; do
    printf "\rAttempt ${green}#$attempt${reset}..."

    # Use 'script' to capture colored output
    if ! script -q $temp_file $* > /dev/null 2>&1; then
      echo
      printf "\nFailed command output:\n"
      cat "$temp_file"
      rm -f "$temp_file"
      break
    fi
    attempt=$((attempt + 1))
  done
}

# }}}

# NOTE: Auto-commands {{{

# Load add-zsh-hook for managing hooks
autoload -Uz add-zsh-hook

# Ring a bell on command failures
bell_on_error() {
  if [[ $? -ne 0 ]]; then
    printf "\a"
  fi
}
add-zsh-hook precmd bell_on_error

# Color codes
local gray=$'\e[37m' 
local purple=$'\e[35m'
local blue=$'\e[34m'
local bold_red=$'\e[31;1m'
local bold_green=$'\e[32;1m'
local bold_yellow=$'\e[33;1m'  # Bold yellow
local nc=$'\e[0m'

# Global variable to store the last executed command
LAST_CMD=""
LAST_CMD_EXECUTED=0

# Code extracted and adapted from here:
#https://github.com/quicknir/nikud/blob/27f4dd0275730a9f64dae7e37db0ae1097834b2e/zsh/zdotdir/color_history.zsh#L1-L86
highlight_to_format() {
    local parts=(${(s/,/)1})
    local before=""
    local after=""
    for part in $parts; do
        case "$part" in
            underline)
                before+="%U"
                after+="%u"
                ;;
            bold)
                before+="%B"
                after+="%b"
                ;;
            fg*)
                local sub_parts=(${(s/=/)part})
                before+="%F{$sub_parts[2]}"
                after+="%f"
                ;;
            bg*)
                local sub_parts=(${(s/=/)part})
                before+="%K{$sub_parts[2]}"
                after+="%k"
                ;;
        esac
    done
    pre_escape=${(%)before}
    post_escape=${(%)after}
}

apply_format_to_substr() {
    local mapped_first=$index_map[$first]
    local mapped_last=$index_map[$last]
    s=$1
    local insert_string=${pre_escape}${s[$mapped_first,$mapped_last]}${post_escape}
    s[$mapped_first,$mapped_last]=$insert_string
}

highlight_to_str() {
    local str=$1
    local highlight_arr_name=$2
    local -A index_map
    local str_length=${#str}
    local i pre_escape post_escape s v

    for i in {1..${#str}}; do index_map[$i]=$i; done

    for highlight in ${(P)${highlight_arr_name}}; do
        local parts=(${(s/ /)highlight})

        if [[ ${#parts} != 3 ]]; then 
            # Sometimes we get bad responses from fast-syntax highlighting
            # e.g. if fed '($index++)', we get
            # 0 1 fg=yellow 1 9 fg=red,bold 9 10 fg=yellow 0 1 fg=green,bold 9 10 fg=green,bold 9 10 bg=blue  1 bg=blue
            # That trailing style doesn't have a begin and end; so we just ignore it
            continue
        fi

        local first=$((parts[1]+1))
        local last=$parts[2]

        if [[ $first -gt $last ]]; then
            # Again, fast-syntax sometimes includes segments like this where start is greater than end
            # have observed it with git commit -m <quoted text>
            continue
        fi

        highlight_to_format $parts[3]

        local pre_escape_len=${#pre_escape}
        local post_escape_len=${#post_escape}
        apply_format_to_substr $str
        str=${(%)s}
        for i in {$first..$last}; do
            v=$index_map[$i]
            index_map[$i]=$((v+pre_escape_len))
        done
        if [[ $last != $str_length ]]; then
            for i in {$((last+1))..$str_length}; do
                v=$index_map[$i]
                index_map[$i]=$((v+pre_escape_len+post_escape_len))
            done
        fi
    done
    # print -r, not echo: zsh's echo would turn a \a typed in the command
    # into a real bell before the running/finished lines print it.
    print -rn -- $str
}

# Highlight the command using fast-syntax-highlighting
highlight_command() {
  local cmd=$1
  local -a reply
  reply=()
  -fast-highlight-process "" $cmd 0
  -fast-highlight-string-process "" "$1"

  local colored_cmd=$(highlight_to_str $cmd reply)

  colored_cmd="${colored_cmd//\$/\\$}"

  print -Pr -- $colored_cmd
}

# List of commands for which to disable info printing
DISABLE_CMD_INFO_LIST=(clear c)

# Show alias commands when executing them
print_info_before_cmd() {
  # Sace the last command executed
  LAST_CMD=$1

  # Convert array to case pattern (pattern1|pattern2|pattern3)
  local patterns="${(j:|:)DISABLE_CMD_INFO_LIST}"

  case $LAST_CMD in
    ${~patterns}) ;;  # Match any pattern, do nothing
    *) 
      # The the command being executed
      local -a words
      words=( ${(z)LAST_CMD} )
      local cmd=${words[1]}

      local cmd_desc=$(whence -v $cmd 2>/dev/null)

      # Remove the "cmd is " or "cmd " prefix
      cmd_desc=${cmd_desc#$cmd }
      cmd="$(highlight_command $cmd)$gray"

      # Apply formatting based on content
      if [[ $cmd_desc == "not found" ]]; then
        cmd_desc="${bold_red}not found"
      elif [[ $cmd_desc =~ "^is an alias for (.+)$" ]]; then
        local alias_target=$(highlight_command ${match[1]})
        cmd_desc="aka ${blue}alias$nc$gray for $alias_target"
      elif [[ $cmd_desc =~ "^is a shell (builtin|function)$" ]]; then
        cmd_desc="aka ${blue}${match[1]}$nc$gray $cmd"
      elif [[ $cmd_desc =~ "^is an autoload shell function$" ]]; then
        cmd_desc="aka ${blue}autoload function$nc$gray $cmd"
      elif [[ $cmd_desc =~ "^is an autoload shell function from (.+)$" ]]; then
        local path="$purple${match[1]}"
        cmd_desc="aka ${blue}autoload function$nc$gray from $path"
      elif [[ $cmd_desc =~ "^is a shell function from (.+)$" ]]; then
        local path="$purple${match[1]}"
        cmd_desc="aka ${blue}function$nc$gray from $path"
      elif [[ $cmd_desc =~ "^is a reserved word$" ]]; then
        cmd_desc="aka ${blue}reserved word$nc$gray $cmd"
      elif [[ $cmd_desc =~ "^is (.+)$" ]]; then
        local executable=$(highlight_command ${match[1]})
        cmd_desc="aka $executable"
      fi

      # Wrap entire description in gray
      cmd_desc="${gray}${cmd_desc}${nc}"
      local last_cmd=$(highlight_command $LAST_CMD)

      # Print the command info
      # print -r, not echo: zsh's echo would turn a \a or \e typed in the
      # command into a real bell or escape (printf '\a' rang three times).
      print -r -- "${gray}┏ running $last_cmd ${gray}(${nc}$cmd_desc${gray})$nc"
  esac

  # Save that a command was executed
  LAST_CMD_EXECUTED=1
}
add-zsh-hook preexec print_info_before_cmd

# Load starship prompt before each prompt render
load_starship_prompt() {
  source $HOME/.config/init_starship.sh
}
load_starship_prompt

# Toggle between short (default) and full starship prompt
toggle_starship_short_mode() {
  case "$1" in
    full)  export STARSHIP_CONFIG="$HOME/.config/starship-full.toml" ;;
    short) unset STARSHIP_CONFIG ;;
    *)
      if [[ "$STARSHIP_CONFIG" == "$HOME/.config/starship-full.toml" ]]; then
        unset STARSHIP_CONFIG
      else
        export STARSHIP_CONFIG="$HOME/.config/starship-full.toml"
      fi
      ;;
  esac
  load_starship_prompt
}

# Redraw the prompt down to the folder name just before the line runs. Git
# state, versions and the vim mode are worth their width while typing; in the
# scrollback they describe a moment that has passed, and only the directory
# still says anything about the command sitting under it.
#
# Built from prompt escapes rather than another starship call, so leaving a
# line behind costs nothing.
# The escapes are written out rather than using %B%F{cyan}, which needs
# termcap and silently renders unstyled without it. 1;36 and 1;32 are what
# starship emits for the directory and the marker, so the two prompts match.
# %{ %} keeps zsh counting the width.
starship_transient_prompt() {
  PROMPT=$'%{\e[1;36m%}%1~%{\e[1;32m%} >%{\e[0m%} '
  RPROMPT=''
  zle .reset-prompt
}

# line-finish runs after the line is edited and before it executes, which is
# where the redraw belongs. add-zle-hook-widget stacks onto the hook instead
# of taking it over, so fast-syntax-highlighting keeps its own handler. Do
# not hand-wrap a widget here: a wrapper has to call whatever it displaced by
# name, and fast-syntax-highlighting rebuilds its widget names every session,
# so the captured name is already gone by the time we would use it.
#
# The precmd hook re-sources init_starship.sh, which puts the full PROMPT
# back for the next line.
if [[ -z "$__starship_transient_installed" ]]; then
  __starship_transient_installed=1
  autoload -Uz add-zle-hook-widget
  zle -N starship_transient_prompt
  add-zle-hook-widget line-finish starship_transient_prompt
fi

# Print info after command execution
print_info_after_cmd() {
  # Save the command status code
  local last_status=$status

  # Reload starship prompt, as it is reset after each cmd execution/interruption
  load_starship_prompt

  if [[ $LAST_CMD_EXECUTED -eq 1 ]]; then
    # Convert array to case pattern (pattern1|pattern2|pattern3)
    local patterns="${(j:|:)DISABLE_CMD_INFO_LIST}"

    case $LAST_CMD in
      ${~patterns}) ;;  # Match any pattern, do nothing
      *) 
        local last_cmd=$(highlight_command "$LAST_CMD")

        # The line reads as a sentence: every word sits in the same plain
        # grey as "finished", and only the values are bold and coloured.
        # $gray sets a colour without clearing bold, so anything bold has
        # to be reset first or the words after it inherit the weight.
        local plain="$nc$gray"
        local duration="$bold_yellow${STARSHIP_DURATION}ms$plain"

        # The exit code carries its own meaning; colour says whether it is
        # the good one, so the emoji that used to label it are redundant.
        if [[ $last_status -eq 0 ]]; then
          last_status="$bold_green$last_status$plain"
        else
          last_status="$bold_red$last_status$plain"
        fi

        print -r -- "$gray┗ finished $last_cmd$plain in $duration with exit code $last_status$nc"
    esac

    echo
    unset LAST_CMD
  fi

  unset LAST_CMD_EXECUTED
}
add-zsh-hook precmd print_info_after_cmd

# }}}

# NOTE: Load private zshrc if it exists {{{

if [ -f ~/.zshrc_private ]; then
  source ~/.zshrc_private
fi

# }}}
