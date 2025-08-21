#!/bin/zsh
# shellcheck disable=all

root=$(git rev-parse --show-toplevel)

pushd "$root/.taku" >/dev/null || {
    echo "Fatal Error: could not find .taku directory." >&2
    exit 1
}

{touch todo.txt done.txt} || {
    echo "Fatal Error: could not create temporary files." >&2
    exit 1
}

todo_file="./todo.txt"
done_file="./done.txt"

if [[ ! -f $todo_file ]]; then
    echo "Todo file not found: $todo_file"
    exit 1
fi

# Filter lines with `TODO:` and extract text after it
lines=()

while IFS= read -r line; do
    lines+=("$(echo "$line" | sed 's/.*TODO: //')")
done < <(rg 'TODO:\s(.*)$' "$todo_file")

if [[ ${#lines[@]} -eq 0 ]]; then
    echo "No TODO items found."
    exit 0
fi

echo "Select a TODO item to mark as done:"
select choice in "${lines[@]}"; do
    echo "You selected: $choice"
    break
done

read -r -p "Enter the number of the item: " choice

if [[ $choice -ge 1 && $choice -le ${#lines[@]} ]]; then
    selected_line="${lines[$((choice - 1))]}"
    echo "$selected_line" >> "$done_file"
    echo "Added to done.txt: $selected_line"
else
    echo "Invalid selection. Exiting."
    exit 1
fi