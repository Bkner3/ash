
version="0.0.01"

if [[ "$1" == "-r" || "$1" == "--run" ]]; then
    FILE="$2"

elif [[ "$1" == "-v" || "$1" == "--version" ]]; then
    echo "B/ASH $version"
    exit 0
fi

SOURCE_CODE=$(cat $FILE) 
PC=-1
while (( PC < $(echo "$SOURCE_CODE" | wc -l) )); do
    ((PC++))
    LINE=$(echo "$SOURCE_CODE" | sed -n "$((PC + 1))p")
    
done

# > go to the next block
# < go to the previous block
# + adds one to the block 
# ! the ASCII prints on the screen the block
# = prints the nunber in the block
# ^ prints a new line
# * declares a functions
# . executes a function correspondent to the number in the block 
# [ starts a loop
# ] ends a loop
# () do the commands inside the nunbem of times of the  block
# {} executes what is inside if the number in the block is bigger that 0
# - subtracts one to the block
# ? makes a group of blocks a functions