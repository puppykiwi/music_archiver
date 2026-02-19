#!/bin/bash

# 1. Define the target directory. 
# Defaults to the current directory (.) if no argument is provided.
TARGET_DIR="${1:-.}"

# 2. Check if the directory exists
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory '$TARGET_DIR' not found."
    exit 1
fi

# Switch to the directory to make renaming easier
cd "$TARGET_DIR" || exit

echo "Processing files in: $(pwd)"
echo "-----------------------------------"

# --- Folder-Wide Duplicate Deletion ---
echo "Scanning for duplicate files based on content..."
declare -A file_hashes

for file in *; do
    if [ -f "$file" ]; then
        # Generate a checksum for the file
        hash=$(shasum -a 256 "$file" | awk '{print $1}')
        
        # If the hash is already in our array, it's a duplicate
        if [[ -n "${file_hashes[$hash]}" ]]; then
            echo "[DELETED] Exact duplicate found: '$file'"
            rm "$file"
        else
            # Otherwise, record the hash and move on
            file_hashes[$hash]="$file"
        fi
    fi
done
echo "Duplicate sweep complete."
echo "-----------------------------------"

# 3. Loop through all files in the directory
for file in *; do
    # Ensure it is a file and not a directory
    if [ -f "$file" ]; then
        
        # 4. Check if the filename matches the pattern:
        # ^       = Start of line
        # [0-9]{2} = Exactly 2 integers
        # \       = Space
        # -       = Hyphen
        # \       = Space
        if [[ "$file" =~ ^[0-9]{2}\ -\ .* ]]; then
            
            # 5. Create the new filename by removing the first 5 characters
            # ${var:offset} takes a substring starting at the offset
            new_name="${file:5}"

            # 6. Safety Check: Ensure we don't overwrite an existing file
            if [ -e "$new_name" ]; then
                echo "[SKIP] Target file '$new_name' already exists. Skipping '$file'."
            else
                # Perform the rename
                mv "$file" "$new_name"
                echo "[OK] Renamed: '$file' -> '$new_name'"
            fi
        fi
    fi
done
