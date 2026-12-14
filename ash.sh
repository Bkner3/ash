
version="0.0.01"

if [[ "$1" == "-r" || "$1" == "--run" ]]; then
    FILE="$2"

elif [[ "$1" == "-v" || "$1" == "--version" ]]; then
    echo "B/ASH $version"
    exit 0

else
    echo "Usage: bash main.sh -r <file>"
    exit 1
fi

if [[ ! -f "$FILE" ]]; then
    echo "Error: File not found"
    exit 1
fi

SOURCE_CODE=$(cat "$FILE")

PC=0
BLOCK=(0)
TOKEN=0

while (( PC < $(echo "$SOURCE_CODE" | wc -l) )); do

    LINE=$(echo "$SOURCE_CODE" | sed -n "$((PC + 1))p")

    for ((i=0; i<${#LINE}; i++)); do
        VALUE=${BLOCK[$TOKEN]}
        CHAR="${LINE:$i:1}"

        case "$CHAR" in 
            ">")
                ((TOKEN++))
                if (( TOKEN >= ${#BLOCK[@]} )); then
                    BLOCK+=(0)
                fi
                ;;     
            "<")
                ((TOKEN--))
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
                ;;
            "=")
                ;;
            "^")
                ;;
            "*")
                ;;
            ".")
                ;;
            "[")
                ;;
            "]")
                ;;
            "(")
                ;;
            ")")
                ;;
            "{")
                ;;
            "}")
                ;;
            
        esac
    echo "CHAR $CHAR; BLOCK:  ${BLOCK[@]}; TOKEN: $TOKEN; VALUE: $VALUE"

    done

    ((PC++))

done


# > go to the next block ç
# < go to the previous block ç
# + adds one to the block 
# - subtracts one to the block
# ! the ASCII prints on the screen the block
# = prints the nunber in the block
# ^ prints a new line
# * declares a functions
# . executes a function correspondent to the number in the block 
# [ starts a loop
# ] ends a loop
# () do the commands inside the nunbem of times of the  block
# {} executes what is inside if the number in the block is bigger that 0