#!/bin/bash

# Input files
WEEKLY_CSV="/var/lib/jenkins/workspace/FORM_TO_EXCELV2/incident_data.csv"
MASTER_CSV="/my_scripts_demo/master/temp/master.csv"

# Sorted output files
SORTED_CSV="/my_scripts_demo/master/temp/master_sorted.csv"
SORTED_HTML="/my_scripts_demo/master/temp/master_sorted.html"
SORTED_XLSX="/my_scripts_demo/master/temp/master_sorted.xlsx"

# Sorting column (1 = first column)
SORT_COL=1

# Ensure master file exists
if [ ! -f "$MASTER_CSV" ]; then
    echo "[INFO] Creating new master CSV file..."
    cp "$WEEKLY_CSV" "$MASTER_CSV"
else
    echo "[INFO] Updating master CSV with unique new rows..."
    cat "$WEEKLY_CSV" "$MASTER_CSV" | sort -t',' -u -k1,999 > master_tmp.csv
    mv master_tmp.csv "$MASTER_CSV"
fi

echo "[INFO] Sorting master CSV by column $SORT_COL..."
sort -t',' -k${SORT_COL},${SORT_COL} "$MASTER_CSV" > "$SORTED_CSV"

echo "[INFO] Generating HTML file..."
{
    echo "<html><body><table border='1'>"
    sed 's/^/<tr><td>/; s/,/<\/td><td>/g; s/$/<\/td><\/tr>/' "$SORTED_CSV"
    echo "</table></body></html>"
} > "$SORTED_HTML"

# XLSX generation (if ssconvert is installed)
if command -v ssconvert >/dev/null 2>&1; then
    echo "[INFO] Generating XLSX file..."
    ssconvert "$SORTED_CSV" "$SORTED_XLSX" >/dev/null 2>&1
else
    echo "[WARN] ssconvert not found → XLSX not generated. Install gnumeric package."
fi

echo "[DONE] Master CSV, sorted CSV, HTML, and XLSX generated successfully."
