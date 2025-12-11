#!/bin/bash
# location /my_scripts_demo/incident_report.sh

# ============================================================
# Incident Data Collector Script
# Collects incident information and outputs Excel + HTML files
# ============================================================

# Output filenames
CSV_FILE="incident_data.csv"
XLSX_FILE="incident_data.xlsx"
HTML_FILE="incident_data.html"
MASTER_FILE="/my_scripts_demo/master/incident_master.csv"

source /usr/lib/cgi-bin/temp/form_v2.txt

#INPUT VALUES
ERP=$ERP
IORP=$IORP
INCIDENT_NUMBER=$INCIDENT_NUMBER
INCIDENT_TEXT=$INCIDENT_TEXT
ASSIGNEE=$ASSIGNEE
DEADLINE=$DEADLINE
STATUS=$STATUS
ACTIONS=$ACTIONS

# If CSV doesn't exist, create header
#if [ ! -f "$CSV_FILE" ]; then
#    echo "erp_group,incident_change,incident_change_number,incident_text,assignee,dead_line,status,actions_taken" >> "$CSV_FILE"
#fi

# If CSV doesn't exist, create header
if [ ! -f "$CSV_FILE" ]; then
    echo "ERP_GROUP,CATEGORY,REFERENCE_NUMBER,TEXT,ASSIGNEE,DEADLINE,STATUS,ACTION_TAKEN" >> "$CSV_FILE"
fi

echo "=== Incident Data Entry ==="

echo "$ERP,\"$IORP\",\"$INCIDENT_NUMBER\",\"$INCIDENT_TEXT\",\"$ASSIGNEE\",$DEADLINE,\"$STATUS\",\"$ACTIONS\"" >> "$CSV_FILE"
#echo "\"$ERP"\,\"$IORP",\"$INCIDENT_NUMBER",\"$INCIDENT_TEXT\",\"$ASSIGNEE\",$DEADLINE,\"$ACTIONS\"" >> "$CSV_FILE"

# Convert CSV to Excel (if ssconvert is available)
if command -v ssconvert &>/dev/null; then
    ssconvert "$CSV_FILE" "$XLSX_FILE" >/dev/null 2>&1
    echo "✅ Excel file created: $XLSX_FILE"
else
    echo "⚠️ ssconvert not found. Skipping Excel export."
fi

# Convert CSV to HTML table
if command -v csvformat &>/dev/null; then
    echo "<html><head><title>TWIN BC TEAM Report</title></head><body><h2>TWIN UNIFIED ICE Report</h2><table border='1'>" > "$HTML_FILE"
    awk -F, 'NR==1{print "<tr>"; for(i=1;i<=NF;i++) print "<th>"$i"</th>"; print "</tr>"} NR>1{print "<tr>"; for(i=1;i<=NF;i++) print "<td>"$i"</td>"; print "</tr>"}' "$CSV_FILE" >> "$HTML_FILE"
    echo "</table></body></html>" >> "$HTML_FILE"
    echo "✅ HTML file created: $HTML_FILE"
else
    echo "⚠️ csvkit not found. Skipping HTML export."
fi

echo "🎉 Data collection complete!"
MASTER_FILE=$CSV_FILE
