#!/bin/bash
# collect.sh - Improved CGI script to collect form data and save it safely

echo "Content-Type: text/html"
echo ""

# Ensure this script only handles POST requests
if [ "$REQUEST_METHOD" != "POST" ]; then
    echo "<p>Error: This script only accepts POST requests.</p>"
    exit 1
fi

# Read POST data using CONTENT_LENGTH (standard CGI variable)
read -n "$CONTENT_LENGTH" POST_DATA

# Function to decode URL-encoded data
urldecode() {
    local data="${1//+/ }"
    printf '%b' "${data//%/\\x}"
}

# Parse fields from POST data (name=value&name2=value2)
for pair in ${POST_DATA//&/ }; do
    key="${pair%%=*}"
    val="${pair#*=}"
    decoded_val="$(urldecode "$val")"
    case "$key" in
        name) INCIDENT_NUMBER="$decoded_val" ;;
        name) INCIDENT_TEXT="$decoded_val" ;;
        name) ASSIGNEE="$decoded_val" ;;
        name) DEADLINE="$decoded_val" ;;
        name) ACTIONS="$decoded_val" ;;
        esac
done

# Store the variables in a file
DATA_FILE="/tmp/form_data.txt"
{
    echo "INCIDENT_NUMBER=\"$INCIDENT_NUMBER\""
    echo "INCIDENT_TEXT=\"$INCIDENT_TEXT\""
    echo "ASSIGNEE=\"$ASSIGNEE\""
    echo "DEADLINE=\"$DEADLINE\""
    echo "ACTIONS=\"$ACTIONS\""
} > "$DATA_FILE"

# Provide feedback to user
echo "<p>✅ Data received successfully!</p>"
echo "<p><strong>Name:</strong> $ASSIGNEE</p>"
echo "<p><strong>Last_Date:</strong> $DEADLINE</p>"
echo "<p>Saved in: $DATA_FILE</p>"
