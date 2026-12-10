# Functions return their result in REPLY because bash...

shopt -s extglob

normalize() {
    local digits=${1##+(0)}
    REPLY=${digits:-0}
}

parse_buttons() {
    local rest=$1
    BUTTONS=()
    while [[ $rest =~ \[([^]]*)\] ]]; do
        BUTTONS+=("${BASH_REMATCH[1]}")
        rest=${rest#*"${BASH_REMATCH[0]}"}
    done
}

press() {
    local value=$1
    local button=$2
    case $button in
        oct)
            printf -v REPLY '%o' "$value"
            ;;
        bksp)
            if (( ${#value} > 1 )); then
                REPLY=${value:0:-1}
            else
                REPLY=0
            fi
            ;;
        \*+([0-9]))
            REPLY=$(( value * 10#${button:1} ))
            ;;
        /+([0-9]))
            REPLY=$(( value / 10#${button:1} ))
            ;;
        +([0-9])'->'+([0-9]))
            local from=${button%%->*}
            local to=${button#*->}
            normalize "${value//"$from"/"$to"}"
            ;;
        +([0-9]))
            if [[ $value == 0 ]]; then
                normalize "$button"
            else
                normalize "$value$button"
            fi
            ;;
        *)
            echo "unknown button [$button]" >&2
            return 1
            ;;
    esac
}

# reachable_sum <presses|any> <max_digits, 0 = unlimited> <buttons...>
reachable_sum() {
    local presses=$1
    local max_digits=$2
    shift 2
    local -A seen=([0]=1)
    local frontier=(0)
    local next=()
    local value
    local button
    local sum=0
    local step=0
    while (( ${#frontier[@]} > 0 )) && [[ $presses == any || $step -lt $presses ]]; do
        next=()
        for value in "${frontier[@]}"; do
            for button in "$@"; do
                press "$value" "$button" || return 1
                if (( max_digits > 0 && ${#REPLY} > max_digits )); then
                    continue
                fi
                if [[ -z ${seen[$REPLY]+set} ]]; then
                    seen[$REPLY]=1
                    next+=("$REPLY")
                fi
            done
        done
        frontier=("${next[@]}")
        step=$(( step + 1 ))
    done
    for value in "${!seen[@]}"; do
        sum=$(( sum + value ))
    done
    REPLY=$sum
}
