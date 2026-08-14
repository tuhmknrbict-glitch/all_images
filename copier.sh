#!/bin/bash
#
# copier.sh
# Interactive version: you type in class names and their codes,
# and it creates a folder for each class and copies matching
# images (<code>.jpg / .jpeg / .png ...) into it.
#
# Images are expected in the SAME folder you run this script from,
# and the class folders are created there too (as subfolders).
#
# USAGE:
#   cd /path/to/folder/with/images
#   bash copier.sh
#

set -uo pipefail

SOURCE_DIR="$(pwd)"
DEST_DIR="$(pwd)"

EXTENSIONS=("jpg" "jpeg" "png" "JPG" "JPEG" "PNG")

echo "Working folder: $SOURCE_DIR"
echo "Enter class name and its codes. Leave class name blank to finish."
echo ""

CLASS_NAMES=()
CLASS_CODES=()

serial=1
while true; do
  read -rp "Class ${serial} name (blank to stop): " name
  if [ -z "$name" ]; then
    break
  fi
  read -rp "Codes for '${name}' (space or comma separated): " codes_raw
  # normalize commas to spaces
  codes=$(echo "$codes_raw" | tr ',' ' ')
  CLASS_NAMES+=("$name")
  CLASS_CODES+=("$codes")
  serial=$((serial + 1))
  echo ""
done

if [ "${#CLASS_NAMES[@]}" -eq 0 ]; then
  echo "No classes entered. Nothing to do."
  exit 0
fi

echo "-----------------------------------"
echo "Processing ${#CLASS_NAMES[@]} class(es)..."
echo "-----------------------------------"

total_missing=0

for i in "${!CLASS_NAMES[@]}"; do
  serial=$((i + 1))
  name="${CLASS_NAMES[$i]}"
  codes="${CLASS_CODES[$i]}"
  count=$(echo "$codes" | wc -w)

  # First pass: find which codes are missing (so folder name can include them)
  missing=0
  missing_codes=""
  for code in $codes; do
    hit=0
    for ext in "${EXTENSIONS[@]}"; do
      if [ -f "$SOURCE_DIR/${code}.${ext}" ]; then
        hit=1
        break
      fi
    done
    if [ "$hit" -eq 0 ]; then
      missing=$((missing + 1))
      total_missing=$((total_missing + 1))
      if [ -z "$missing_codes" ]; then
        missing_codes="$code"
      else
        missing_codes="${missing_codes},${code}"
      fi
    fi
  done

  if [ "$missing" -gt 0 ]; then
    folder="$DEST_DIR/${serial} ${name}(${count})(${missing} missing-${missing_codes})"
  else
    folder="$DEST_DIR/${serial} ${name}(${count})"
  fi
  mkdir -p "$folder"

  # Second pass: copy whatever images do exist
  found=0
  for code in $codes; do
    for ext in "${EXTENSIONS[@]}"; do
      src="$SOURCE_DIR/${code}.${ext}"
      if [ -f "$src" ]; then
        cp "$src" "$folder/"
        found=$((found + 1))
        break
      fi
    done
  done

  if [ "$missing" -gt 0 ]; then
    echo "Class ${serial} ${name}(${count}) -> copied ${found}/${count} images (missing: ${missing} -> codes: ${missing_codes})"
  else
    echo "Class ${serial} ${name}(${count}) -> copied ${found}/${count} images (missing: 0)"
  fi
done

echo ""
echo "Done. Total missing images across all classes: ${total_missing}"
