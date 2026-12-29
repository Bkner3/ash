
#!/bin/bash

version="0.0.01"

while getopts "r:d:vs" opt; do
    case "$opt" in
        r)
            FILE="$OPTARG"
            ;;
        d)

            FILE="$OPTARG"
            DEBUG=true
            ;;
        v)
            echo "B/ASH $version"
            exit 0
            ;;
        s)
            echo "I don't have a shell yet, but you can use the -r option to run a file."
            exit 0
            ;;
        *)
            FILE="$OPTARG"
            ;;
    esac
done

if [[ ! -f "$FILE" ]]; then
    echo "Error: File not found"
    exit 1
fi

SOURCE_CODE=$(cat "$FILE")

execute_line() {

    local LINE="$1"
    local LOOP_ID1=false
    local FUNCTION=false
    local i j k
    local CHAR
    local CHAR_F
    local LOOP_STACK
    local LOOP_CHAR
    local REPEAT REPEAT_N

    for ((i=0; i<${#LINE}; i++)); do

        VALUE=${BLOCK[$TOKEN]}
        CHAR="${LINE:$i:1}"

        case "$CHAR" in

            "#")
                break
                ;;

            ">")
                ((TOKEN++))
                if (( TOKEN >= ${#BLOCK[@]} )); then
                    BLOCK+=(0)
                fi
                ;;
            "<")
                if (( TOKEN > 0 )); then
                    ((TOKEN--))
                fi
                ;;

            "+")
                ((BLOCK[TOKEN]++))
                ;;

            "-")
                ((BLOCK[TOKEN]--))
                ;;

            "!")
                printf "\\$(printf '%03o' "${BLOCK[$TOKEN]}")"

                ;;

            "=")
                echo "${BLOCK[$TOKEN]}"
                ;;

            "^")
                echo
                ;;

            ",")
                read -n 1 INPUT
                BLOCK[$TOKEN]=$(printf '%d' "'$INPUT")
                ;;
            ";")
                read -r INPUT_k

                for ((c=0; c<${#INPUT_k}; c++)); do
                    CHAR_k="${INPUT_k:$c:1}"
                    BLOCK[$((TOKEN+c))]=$(printf '%d' "'$CHAR_k")
                done
                ;;
            "*")
                if [[ "$FUNCTION" == false ]]; then
                    TMP=""
                    for ((f=i+1; f<${#LINE}; f++)); do
                        CHAR_F="${LINE:$f:1}"

                        if [[ "$CHAR_F" == "*" ]]; then
                            i=$f
                            break
                        else
                            TMP+="$CHAR_F"
                        fi
                    done

                    FUNCTION_LIST_CODE+=("$TMP")
                else
                    FUNCTION=false
                fi
                ;;

            ".")
                execute_line "${FUNCTION_LIST_CODE[${BLOCK[$TOKEN]}]}"
                ;;
            "'")
                GO_TO_BLOCK="${BLOCK[$TOKEN]}"
                BLOCK[$TOKEN]="${BLOCK[$GO_TO_BLOCK]}"
                ;;
            "[")
                ;;

            "]")
                ;;

            "(")

                REPEAT_N="${BLOCK[$TOKEN]}"
                REPEAT=""
                LOOP_STACK=0

                ((BLOCK[TOKEN] = 0))

                for ((j=i+1; j<${#LINE}; j++)); do

                    LOOP_CHAR="${LINE:$j:1}"

                    if [[ "$LOOP_CHAR" == "(" ]]; then
                        ((LOOP_STACK++))
                    fi

                    if [[ "$LOOP_CHAR" == ")" ]]; then
                        if (( LOOP_STACK > 0 )); then
                            ((LOOP_STACK--))
                        else
                            break
                        fi
                    fi

                    REPEAT+="$LOOP_CHAR"

                done

                for ((k=0; k<REPEAT_N; k++)); do
                    execute_line "$REPEAT"
                done

                i=$j
                ;;

            ")")
                return
                ;;

            "{")
                ;;

            "}")
                ;;

        esac

        VALUE=${BLOCK[$TOKEN]}
        CHAR="${LINE:$i:1}"

        if [[ "$DEBUG" == true ]]; then
            echo "CHAR $CHAR; BLOCK: ${BLOCK[@]}; TOKEN: $TOKEN; VALUE: $VALUE"
        fi

    done
}

main() {

    PC=0
    BLOCK=(0)
    TOKEN=0

    FUNCTION_LIST_PC=()
    FUNCTION_LIST_I=()
    FUNCTION_LIST_CODE=()

    while (( PC < $(echo "$SOURCE_CODE" | wc -l) )); do

        LINE=$(echo "$SOURCE_CODE" | sed -n "$((PC + 1))p")

        execute_line "$LINE"

        ((PC++))

    done

    echo
}

main

# > go to the next block
# < go to the previous block
# + adds one to the block
# - subtracts one from the block
# ! prints ASCII
# = prints the number in the block
# ^ prints a new line
# , receives user input
# ' go to the indicated block and copy the value to the current block
# * declares a function
# . executes a function
# [] starts a loop
# () executes commands the number of times in the block
# {} conditional execution
