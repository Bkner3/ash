#/bin/bash
version="0.0.01"
case "$1" in
    -r|--run)
        FILE="$2"
        ;;
    -v|--version)
        echo "B/ASH $version"
        exit 0
        ;;
    -s|--shell)
        echo "I don't have a shell yet, but you can use the -r option to run a file."
        ;;
    *)
        echo "Usage: bash main.sh -r <file>"
        exit 1
        ;;
esac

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
    

    for ((i=0; i<${#LINE}; i++)); do
        VALUE=${BLOCK[$TOKEN]}
        CHAR="${LINE:$i:1}"
        #echo "CHAR= $CHAR" 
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
            echo -en "\\x$(printf '%02x' "${BLOCK[$TOKEN]}")"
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
            "*")
                if [[ "$FUNCTION" = false ]]; then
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
            "[")
                ;;
            "]")
                ;;
            "(")
                REPEAT_N="${BLOCK[$TOKEN]}"
                REPEAT=""
                ((BLOCK[TOKEN] = 0))
                for ((j=i+1; j<${#LINE}; j++)); do
                    LOOP_CHAR="${LINE:$j:1}"

                    if [[ "$LOOP_CHAR" == ")" ]]; then
                        break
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
    echo "CHAR $CHAR; BLOCK:  ${BLOCK[@]}; TOKEN: $TOKEN; VALUE: $VALUE"
    #echo "TOKEN= $TOKEN | BLOCK= (${BLOCK[*]})"
    done
}

main() {
PC=0
BLOCK=(0)
TOKEN=0
LOOP_STACK=()
FUNCTION_LIST_PC=()
FUNCTION_LIST_I=()
FUNCTION_LIST_CODE=()
while (( PC < $(echo "$SOURCE_CODE" | wc -l) )); do

    LINE=$(echo "$SOURCE_CODE" | sed -n "$((PC + 1))p")
    execute_line $LINE
    ((PC++))

done
echo 
}

main
# > go to the next block ç
# < go to the previous block ç
# + adds one to the block ç
# - subtracts one to the block ç
# ! the ASCII prints on the screen the block ç
# = prints the nunber in the block ç
# ^ prints a new line ç
# , recives user input and puts it in the block  
# * declares a functions
# . executes a function correspondent to the number in the block 
# [] starts a loop
# () do the commands inside the nunbem of times of the  block
# {} executes what is inside if the number in the block is bigger that 0