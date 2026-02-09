#!/bin/bash

# --- CONFIGURATION ---
TIKTOK_REGEX="[a-fA-F0-9]{32}_[0-9]{13}"
# Common Android paths: 
# /sdcard/DCIM/Camera 
# /sdcard/Pictures/TikTok
# /sdcard/Movies
ANDROID_DIR="${1:-/sdcard/DCIM/Camera}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 1. Check if ADB is connected
if ! adb get-state 1>/dev/null 2>&1; then
    echo -e "${RED}Error: No device connected via ADB.${NC}"
    exit 1
fi

echo -e "${YELLOW}Scanning Android directory: ${NC}$ANDROID_DIR"

# 2. Get list of files from Android
# We use 'ls' and filter locally because Android's 'find' is inconsistent
all_files=$(adb shell "ls -p '$ANDROID_DIR' | grep -v /")

if [ -z "$all_files" ]; then
    echo -e "${GREEN}Directory is empty or does not exist.${NC}"
    exit 0
fi

# 3. Filter files locally using our Regex
matches=()
while IFS= read -r filename; do
    # Remove hidden carriage return (\r) character ADB often adds
    clean_name=$(echo "$filename" | tr -d '\r')
    
    if [[ "$clean_name" =~ $TIKTOK_REGEX ]]; then
        matches+=("$clean_name")
    fi
done <<< "$all_files"

count=${#matches[@]}

# 4. Show results
if [ "$count" -eq 0 ]; then
    echo -e "${GREEN}No TikTok-pattern files found.${NC}"
    exit 0
fi

echo -e "${RED}Found $count matching files on device:${NC}"
for file in "${matches[@]}"; do
    echo "  - $file"
done

echo -e "\nTotal: ${RED}$count files selected.${NC}"

# 5. Confirmation
read -p "Delete these $count files from your phone? (y/N): " confirm

if [[ "$confirm" =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Deleting...${NC}"
    for file in "${matches[@]}"; do
        # We wrap the path in quotes to handle potential spaces
        adb shell "rm '$ANDROID_DIR/$file'"
        echo -e "${GREEN}Deleted:${NC} $file"
    done
    echo -e "${GREEN}Cleanup finished.${NC}"
    
    # Optional: Refresh Android Media Store so the gallery updates immediately
    echo "Refreshing Gallery..."
    adb shell "am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d 'file://$ANDROID_DIR'" > /dev/null
else
    echo -e "${YELLOW}Cancelled. No files were removed.${NC}"
fi
