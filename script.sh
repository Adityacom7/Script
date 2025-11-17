#!/bin/bash

#           CONNECTIVITY PROFILE             #

CONFIG_PROFILE="path_to/connection.conf"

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

# 1 — Validate required parameters
if [[ -z "$ENDPOINT" || -z "$BUCKET" ]]; then
    echo "ERROR: Missing mandatory configuration (ENDPOINT/BUCKET)."
    exit 1
fi

# 2 — Validate credentials (if provided)
if [[ -n "$ACCESS_KEY" && -n "$SECRET_KEY" ]]; then
    export AWS_ACCESS_KEY_ID="$ACCESS_KEY"
    export AWS_SECRET_ACCESS_KEY="$SECRET_KEY"
fi

# 3 — Check authentication + bucket accessibility
s3cmd ls "s3://$BUCKET" --host="$ENDPOINT" --host-bucket="%(bucket)s.$ENDPOINT" >/dev/null 2>&1

if [[ $? -ne 0 ]]; then
    echo "ERROR: S3 connectivity failed — invalid credentials, endpoint, or bucket."
    exit 1
fi

echo "S3 connectivity validated successfully."


##############################################
#           FILE PUSH CONFIG                 #
##############################################
SOURCE_FILE="/home/ubuntu/adi/adi.conf"
FOLDER="tmp"
RENAMED_FILE="${BUCKET}_${FOLDER}_$(date +%F_%H-%M-%S).log"


##############################################
#               EXECUTION BLOCK              #
##############################################
echo "Uploading $SOURCE_FILE to s3://$BUCKET/$FOLDER/$RENAMED_FILE …"

s3cmd put "$SOURCE_FILE" "s3://$BUCKET/$FOLDER/$RENAMED_FILE" \
    --host="$ENDPOINT" \
    --host-bucket="%(bucket)s.$ENDPOINT"

if [[ $? -eq 0 ]]; then
    echo "Upload completed successfully."
else
    echo "Upload failed — check logs and connectivity settings."
fi
