# Loaded in the dedicated Persona zsh terminal.
function git {
    local action="${1-}" effect="" before="" after="" arg target_code=0 preview=0
    case "$action" in
        add) effect=frames; if [ "$#" -eq 1 ]; then set -- add .; fi ;;
        commit) effect=commit; before=$(command git rev-parse --verify --quiet HEAD) || before="" ;;
        status) effect=status-clean ;;
        switch) effect=switch ;;
        *) command git "$@"; return $? ;;
    esac
    for arg in "$@"; do
        case "$arg" in --dry-run|--help|-h) preview=1 ;; esac
        if [ "$action" = add ] && [ "$arg" = -n ]; then preview=1; fi
    done
    command git "$@" || target_code=$?
    if [ "$target_code" -eq 0 ] && [ "$preview" -eq 0 ]; then
        if [ "$action" = commit ]; then
            after=$(command git rev-parse --verify --quiet HEAD)
            if [ -z "$after" ] || [ "$after" = "$before" ]; then return 0; fi
        fi
        /usr/bin/osascript -l JavaScript "$PERSONA_FX_DIR/mac/overlay.js" "$PERSONA_FX_DIR/.fx/$effect" >/dev/null || printf '%s\n' 'Persona Git FX could not display the animation.' >&2
    fi
    return "$target_code"
}
printf '%s\n' 'Persona ready: git add | git status | git commit | git switch'
