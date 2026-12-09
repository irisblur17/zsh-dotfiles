#!/usr/bin/env zsh

if [ -z "${ZSH_VERSION:-}" ]; then
    printf '%s\n' 'Load this tool in Zsh with: source ./scripts/prompt-preview.zsh' >&2
    return 2 2>/dev/null || exit 2
fi

if [[ $ZSH_EVAL_CONTEXT != *:file && ${1:-} != demo ]]; then
    print -ru2 -- 'Run ./scripts/prompt-preview.zsh demo [preset] [--interactive] to preview a preset.'
    print -ru2 -- 'Source ./scripts/prompt-preview.zsh to switch the prompt in the current shell.'
    exit 2
fi

typeset -g _starship_preview_root=${${(%):-%x}:A:h:h}/appearance

function _starship_preview_find {
    local choice=$1 candidate theme
    local root=$_starship_preview_root

    [[ $choice == *.toml ]] || choice+=.toml
    theme=${choice%.toml}
    if [[ $theme != */* && $theme != external && -f $root/$theme/starship.toml ]]; then
        choice=$theme/starship.toml
    fi

    case $choice in
        /*|./*|../*) candidate=$choice ;;
        external/*) candidate=$root/$choice ;;
        */*)
            candidate=$root/$choice
            [[ -f $candidate ]] || candidate=$choice
            ;;
        *) candidate=$root/external/$choice ;;
    esac

    if [[ ! -f $candidate || ! -r $candidate ]]; then
        print -ru2 -- "Preset not found or unreadable: $choice"
        return 1
    fi
    print -r -- "${candidate:a}"
}

function _starship_preview_render {
    local label=$1 directory=$2 exit_code=${3:-0} duration_ms=${4:-0}
    local left right width=${COLUMNS:-0}
    (( width > 0 )) || width=80
    local -a args=(
        --logical-path "$HOME/Projects/${directory:t}"
        --terminal-width "$width"
        --status "$exit_code"
        --cmd-duration "$duration_ms"
    )

    builtin cd -q -- "$directory" || return
    left=$(command starship prompt "${args[@]}") || return
    right=$(command starship prompt --right "${args[@]}") || return
    print -r -- "$label"
    print -r -- "${left#$'\n'}"
    if [[ -n $right ]]; then
        print -r -- "  Right prompt  $right"
    fi
    print
}

function _starship_preview_plugin {
    local bundle=$1 entry=$2 plugin_dir=${3:-}
    if [[ -z $plugin_dir || ! -r $plugin_dir/$entry ]]; then
        if (( ! $+functions[antidote] )); then
            local init
            local -a fpath=("${_starship_preview_root:h}/.zfunctions" "${fpath[@]}")
            autoload -Uz antidote-init-path
            init=$(antidote-init-path 2>/dev/null) || return
            source "$init" || return
        fi
        plugin_dir=$(antidote path "$bundle") || return
    fi
    [[ -n $plugin_dir && -r $plugin_dir/$entry ]] || return 1
    print -r -- "$plugin_dir/$entry"
}

function _starship_preview_highlight_line {
    local line=$1 span style attribute active_style=none rendered
    local reset_style=$'%b%u\e[0m'
    local -a reply fields styles
    local -i index start end

    -fast-highlight-init
    -fast-highlight-process '' "$line" 0
    # Highlight ranges are zero-based, with later ranges taking precedence.
    for span in "${reply[@]}"; do
        fields=(${=span})
        [[ ${fields[1]:-} == (|-)<-> && ${fields[2]:-} == (|-)<-> ]] || continue
        start=$(( fields[1] + 1 ))
        end=$fields[2]
        (( start >= 1 )) || start=1
        (( end <= ${#line} )) || end=${#line}
        for (( index = start; index <= end; ++index )); do
            styles[index]=${fields[3]}
        done
    done

    for (( index = 1; index <= ${#line}; ++index )); do
        style=${styles[index]:-none}
        if [[ $style != $active_style ]]; then
            [[ $active_style == none ]] || rendered+=$reset_style
            for attribute in ${(s:,:)style}; do
                case $attribute in
                    fg=*) rendered+="%F{${attribute#fg=}}" ;;
                    bg=*) rendered+="%K{${attribute#bg=}}" ;;
                    bold) rendered+='%B' ;;
                    underline) rendered+='%U' ;;
                esac
            done
            active_style=$style
        fi
        rendered+=${line[index]//\%/%%}
    done
    [[ $active_style == none ]] || rendered+=$reset_style
    print -Pr -- "$rendered"
}

function _starship_preview_syntax {
    local theme=$1 plugin=$2 mode=$3 preview_dir=$4
    local sample='grep -n -- "Atlas" README.md | head -n 2'

    setopt interactive_comments
    if [[ $mode == --interactive ]]; then
        local tab_theme=${theme:h}/fzf-tab.zsh tab_plugin
        if [[ -r $tab_theme ]]; then
            if (( $+commands[fzf] )) && tab_plugin=$(_starship_preview_plugin \
                aloxaf/fzf-tab fzf-tab.plugin.zsh "${FZF_TAB_HOME:-}"); then
                command mkdir -- notes reports scripts || return
            else
                print -ru2 -- 'Tab completion preview requires fzf and an installed fzf-tab plugin.'
            fi
        fi
        export STARSHIP_PREVIEW_FSH=$plugin STARSHIP_PREVIEW_SYNTAX=$theme STARSHIP_PREVIEW_SAMPLE=$sample
        export STARSHIP_PREVIEW_FZF_TAB=$tab_plugin STARSHIP_PREVIEW_FZF_THEME=$tab_theme
        command cat > "$preview_dir/.zshrc" <<'ZSH' || return
unset HISTFILE
setopt interactive_comments
if [[ -n $STARSHIP_PREVIEW_FZF_TAB ]]; then
    TMPPREFIX=$ZDOTDIR/zsh
    autoload -Uz compinit
    compinit -D || exit 1
    source "$STARSHIP_PREVIEW_FZF_THEME" || exit 1
    source "$STARSHIP_PREVIEW_FZF_TAB" || exit 1
fi
source "$STARSHIP_PREVIEW_FSH" || exit 1
fast-theme -q "$STARSHIP_PREVIEW_SYNTAX" || exit 1
starship_preview_init=$(command starship init zsh) || exit 1
eval "$starship_preview_init" || exit 1
unset starship_preview_init

autoload -Uz add-zle-hook-widget
function _starship_preview_load_sample {
    BUFFER=$STARSHIP_PREVIEW_SAMPLE
    zle end-of-line
    add-zle-hook-widget -d line-init _starship_preview_load_sample
}
add-zle-hook-widget line-init _starship_preview_load_sample
ZSH
        print -r -- 'Zsh preview shell · exit to return'
        [[ -z $tab_plugin ]] || print -r -- 'Press Ctrl+U, type cd and a space, then press Tab to preview completion.'
        ZDOTDIR=$preview_dir command zsh -i
        return
    fi

    source "$plugin" || return
    fast-theme -q "$theme" || return
    print -r -- 'Zsh syntax highlighting'
    _starship_preview_highlight_line "$sample"
    _starship_preview_highlight_line 'git status --short'
    _starship_preview_highlight_line 'print -r -- $PWD > /dev/null # example'
    _starship_preview_highlight_line 'preview-unknown-command --quiet'
    print
}

function _starship_preview_demo() (
    local preview_dir
    preview_dir=$(command mktemp -d "${TMPDIR:-/tmp}/starship-features.XXXXXXXX") || return
    preview_dir=${preview_dir:a}
    trap 'command rm -rf -- "$preview_dir"' EXIT

    local plain=$preview_dir/notes repo=$preview_dir/atlas
    local python_project=$preview_dir/python-app node_project=$preview_dir/node-app
    local syntax=${1:h}/syntax-highlighting.ini plugin mode=${2:-}
    command mkdir -p -- "$plain" "$repo" "$python_project" "$node_project" || return

    export STARSHIP_CONFIG=$1 STARSHIP_CACHE=$preview_dir/cache
    export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
    unset STARSHIP_SHELL STARSHIP_SESSION_KEY
    unset SSH_CONNECTION SSH_CLIENT SSH_TTY
    unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
    unset GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_CONFIG_COUNT GIT_CONFIG_PARAMETERS
    unset CONDA_DEFAULT_ENV CONDA_PREFIX CONDA_SHLVL VIRTUAL_ENV

    command git -C "$repo" init -q -b main --template= || return
    print -r -- '# Atlas' > "$repo/README.md" || return
    command git -C "$repo" add -- README.md || return
    command git -C "$repo" -c user.name='Prompt Preview' -c user.email=preview@example.invalid \
        -c commit.gpgSign=false commit -qm 'Initial commit' || return

    if [[ -r $syntax ]] && plugin=$(_starship_preview_plugin \
        zdharma-continuum/fast-syntax-highlighting fast-syntax-highlighting.plugin.zsh "${FAST_BASE_DIR:-}"); then
        export FAST_WORK_DIR=$preview_dir/fsh
        command mkdir -p -- "$FAST_WORK_DIR" || return
        # The preview uses one theme throughout, including inside command substitutions.
        : > "$FAST_WORK_DIR/secondary_theme.zsh" || return
        builtin cd -q -- "$repo" || return
        _starship_preview_syntax "$syntax" "$plugin" "$mode" "$preview_dir" || return
        [[ $mode == --interactive ]] && return 0
    elif [[ $mode == --interactive ]]; then
        print -ru2 -- 'Interactive preview requires a syntax-highlighting.ini and an installed fast-syntax-highlighting plugin.'
        return 1
    elif [[ -r $syntax ]]; then
        print -r -- 'Zsh syntax highlighting unavailable · fast-syntax-highlighting was not found.'
        print
    fi

    _starship_preview_render 'Plain directory' "$plain" || return
    _starship_preview_render 'Git · clean branch' "$repo" || return
    SSH_CONNECTION='192.0.2.1 50123 192.0.2.2 22' \
        _starship_preview_render 'SSH · simulated remote session' "$repo" 0 12000 || return

    print -r -- 'Edited line' >> "$repo/README.md" || return
    print -r -- 'New staged file' > "$repo/CHANGELOG.md" || return
    command git -C "$repo" add -- CHANGELOG.md || return
    print -r -- 'New untracked file' > "$repo/notes.txt" || return
    _starship_preview_render 'Git · staged, modified and untracked' "$repo" || return

    CONDA_DEFAULT_ENV=demo-conda CONDA_PREFIX="$preview_dir/demo-conda" CONDA_SHLVL=1 \
        _starship_preview_render 'Conda · demo-conda' "$repo" || return

    print -r -- 'print("hello")' > "$python_project/app.py" || return
    VIRTUAL_ENV="$preview_dir/demo-python" \
        _starship_preview_render 'Python virtualenv · demo-python' "$python_project" || return

    print -r -- '{"name":"demo-app","version":"1.0.0"}' > "$node_project/package.json" || return
    _starship_preview_render 'Node.js · package.json' "$node_project" || return
    _starship_preview_render 'Slow command · 12 seconds' "$repo" 0 12000 || return
    _starship_preview_render 'Failed command · exit 1' "$plain" 1
)

function prompt-preview {
    emulate -L zsh

    local choice=${1:-list}
    local root=$_starship_preview_root
    local usage=$'Usage: prompt-preview [list | reset | <preset> | <path.toml>]\n       prompt-preview demo [<preset> | <path.toml>] [--interactive]\n       ./scripts/prompt-preview.zsh demo [<preset> | <path.toml>] [--interactive]'
    local candidate name mode
    local max_args=1
    [[ $choice == demo ]] && max_args=3

    if (( $# > max_args )); then
        print -ru2 -- "$usage"
        return 2
    fi

    case $choice in
        help|-h|--help)
            print -r -- "$usage"
            ;;
        list)
            for candidate in "$root"/*/*.toml(N-.); do
                name=${candidate#"$root"/}
                case $name in
                    external/*) ;;
                    */starship.toml) name=${name%/starship.toml} ;;
                    *) continue ;;
                esac
                if [[ $candidate == "${${STARSHIP_CONFIG:-}:a}" ]]; then
                    print -r -- "* $name"
                else
                    print -r -- "  $name"
                fi
            done
            ;;
        demo)
            shift
            if [[ ${argv[-1]:-} == --interactive ]]; then
                mode=--interactive
                argv[-1]=()
            fi
            if (( $# > 1 )); then
                print -ru2 -- "$usage"
                return 2
            fi
            if (( $# )); then
                candidate=$(_starship_preview_find "$1") || return
            else
                candidate=${STARSHIP_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml}
            fi
            _starship_preview_demo "${candidate:a}" "$mode"
            ;;
        reset)
            if (( ! ${+_starship_preview_previous_type} )); then
                print -r -- 'No preview is active.'
                return 0
            fi

            case $_starship_preview_previous_type in
                '') unset STARSHIP_CONFIG || return ;;
                *-export*) typeset -gx STARSHIP_CONFIG="$_starship_preview_previous" || return ;;
                *) typeset -g +x STARSHIP_CONFIG="$_starship_preview_previous" || return ;;
            esac
            unset _starship_preview_previous_type _starship_preview_previous
            print -r -- 'Restored the previous Starship configuration.'
            ;;
        *)
            candidate=$(_starship_preview_find "$choice") || return
            local previous_type=${parameters[STARSHIP_CONFIG]-}
            local previous_value=${STARSHIP_CONFIG-}
            typeset -gx STARSHIP_CONFIG=$candidate || return

            if (( ! ${+_starship_preview_previous_type} )); then
                typeset -g _starship_preview_previous_type=$previous_type
                typeset -g _starship_preview_previous=$previous_value
            fi
            print -r -- "Previewing $STARSHIP_CONFIG"
            ;;
    esac
}

if (( $# )); then
    prompt-preview "$@"
fi
