#!/bin/bash
# collect.sh - CGI script to handle form POST and save variables

echo "Content-type: text/html"
echo ""

# Read POST data
read POST_DATA

# Parse name and email from POST data (URL-encoded)
INCIDENT_NUMBER=$(echo "$POST_DATA" | sed -n 's/.*INCIDENT_NUMBER=\([^&]*\).*/\1/p' | sed 's/%20/ /g')
INCIDENT_TEXT=$(echo "$POST_DATA" | sed -n 's/.*INCIDENT_TEXT=\([^&]*\).*/\1/p' | sed 's/%40/@/g')
ASSIGNEE=$(echo "$POST_DATA" | sed -n 's/.*ASSIGNEE=\([^&]*\).*/\1/p' | sed 's/%40/@/g')
DEADLINE=$(echo "$POST_DATA" | sed -n 's/.*DEADLINE=\([^&]*\).*/\1/p' | sed 's/%40/@/g')
ACTIONS=$(echo "$POST_DATA" | sed -n 's/.*ACTIONS=\([^&]*\).*/\1/p' | sed 's/%40/@/g')

# Save to a file for the next script
DATA_FILE="/tmp/form_data.txt"
#echo "INCIDENT_NUMBER=$INCIDENT_NUMBER" > "$DATA_FILE"
#echo "INCIDENT_TEXT=$INCIDENT_TEXT" >> "$DATA_FILE"
#echo "ASSIGNEE=$ASSIGNEE" >> "$DATA_FILE"
#echo "DEADLINE=$DEADLINE" >> "$DATA_FILE"
#echo "ACTIONS=$ACTIONS" >> "$DATA_FILE"
echo "INCNUMBER=" > "$DATA_FILE"

# Display confirmation to user
echo "<p>Thank you, <strong>${ASSIGNEE}</strong>! Your data has been saved.</p>"
echo "<p>Email recorded as: <strong>${INCIDENT_NUMBER}</strong></p>"
echo "<p>Saved in: ${DATA_FILE}</p>"
