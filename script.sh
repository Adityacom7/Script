#!/bin/bash

#           CONNECTIVITY PROFILE             #
CONFIG_PROFILE="/home/ubuntu/test.conf"

if [[ -f "$CONFIG_PROFILE" ]]; then
    source "$CONFIG_PROFILE"
else
    echo "ERROR: Connection profile missing — $CONFIG_PROFILE"
    exit 1
fi


##############################################
#        PRE-FLIGHT CONNECTIVITY CHECK       #
##############################################
echo "Executing S3 connectivity validation…"

# Mandatory config validation
if [[ -z "$ENDPOINT" || -z "$BUCKET" ]]; then
    echo "ERROR: Missing mandatory configuration (ENDPOINT/BUCKET)."
    exit 1
fi

# Load credentials
export AWS_ACCESS_KEY_ID="$ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="$SECRET_KEY"

# Direct S3 connectivity validation
s3cmd ls "s3://$BUCKET" --host="$ENDPOINT" --host-bucket="" >/dev/null 2>&1
if [[ $? -ne 0 ]]; then
    echo "ERROR: S3 connectivity failed — invalid credentials, endpoint, or bucket."
    exit 1
fi

echo "S3 connectivity validated successfully."


##############################################
#          MULTI-FILE UPLOAD ENGINE          #
##############################################

YEAR=$(date +%Y)
MONTH=$(date +%m)
DAY=$(date +%d)
HOSTNAME=$(hostname)

# Loop through file list
for INDEX in "${!FILE_PATHS[@]}"; do
    FILE_PATH="${FILE_PATHS[$INDEX]}"
    COMPONENT="${COMPONENTS[$INDEX]}"

    if [[ ! -f "$FILE_PATH" ]]; then
        echo "Skipping missing file: $FILE_PATH"
        continue
    fi

    FILE_NAME=$(basename "$FILE_PATH")

    TARGET="s3://$BUCKET/$COMPONENT/$YEAR/$MONTH/$DAY/$HOSTNAME/$FILE_NAME"

    echo "Uploading $FILE_PATH → $TARGET"

    s3cmd put "$FILE_PATH" "$TARGET" \
        --host="$ENDPOINT" \
        --host-bucket=""

    if [[ $? -eq 0 ]]; then
        echo "Upload successful: $FILE_NAME"
    else
        echo "Upload failed: $FILE_NAME"
    fi
done

echo "All eligible files processed."