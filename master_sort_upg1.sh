#!/bin/bash

# Input files
WEEKLY_CSV="/var/lib/jenkins/workspace/FORM_TO_EXCELV2/incident_data.csv"
MASTER_CSV="/var/lib/jenkins/workspace/FORM_TO_EXCELV2/incident_master.csv"

# Sorted output files
SORTED_CSV="/my_scripts_demo/master/temp/master_sorted.csv"
SORTED_HTML="/var/lib/jenkins/workspace/Master_File_With_Sort/master_sorted.html"
SORTED_XLSX="/var/lib/jenkins/workspace/Master_File_With_Sort/master_sorted.xlsx"
WORKDIR="work_tmp"

# Create temp workspace
mkdir -p "$WORKDIR"

MASTER_TMP="$WORKDIR/master_tmp.csv"
SORT_TMP="$WORKDIR/sorted.csv"

# ---------------------------------------------
# STEP 1: Ensure master.csv exists
# ---------------------------------------------
if [ ! -f "$MASTER_CSV" ]; then
    echo "[INFO] Master file does not exist. Creating from source..."
    cp "$WEEKLY_CSV" "$MASTER_CSV"
    echo "[INFO] Master CSV created."
fi

# ---------------------------------------------
# STEP 2: Append source.csv data to master.csv (excluding header)
# ---------------------------------------------
echo "[INFO] Merging data into master file..."

(
    # Keep header from master
    head -n 1 "$MASTER_CSV"

    # Append all rows from master except header
    tail -n +2 "$MASTER_CSV"

    # Append new source rows except header
    tail -n +2 "$WEEKLY_CSV"
) > "$MASTER_TMP"

# ---------------------------------------------
# STEP 3: Remove duplicates (full-row dedupe)
# ---------------------------------------------
echo "[INFO] Removing duplicate rows..."
# Skip header, dedupe, then re-attach header
( 
    head -n 1 "$MASTER_TMP"
    tail -n +2 "$MASTER_TMP" | sort -u
) > "$MASTER_CSV"

# ---------------------------------------------
# STEP 4: Sort master.csv while skipping header
# Sorting by column 1 (default). Change -k1 to -k<N> as needed.
# ---------------------------------------------
echo "[INFO] Sorting master CSV (skipping header)..."

header=$(head -n 1 "$MASTER_CSV")
tail -n +2 "$MASTER_CSV" | sort -t',' -k1,1 > "$SORT_TMP"

# Rebuild CSV in sorted order
{
    echo "$header"
    cat "$SORT_TMP"
} > "$MASTER_CSV"

# ---------------------------------------------
# STEP 5: Create XLSX and HTML outputs
# ---------------------------------------------
echo "[INFO] Creating XLSX and HTML outputs..."

# Option A: csvkit (recommended)
if command -v csv2html >/dev/null 2>&1; then
    csv2html "$MASTER_CSV" > "$SORTED_HTML"
else
	if command -v csvlook >/dev/null 2>&1; then
    echo "[INFO] csvkit installed but csv2html missing. Generating simple HTML..."
    {
        echo "<html><body><pre>"
        csvlook "$MASTER_CSV"
        echo "</pre></body></html>"
    } > "$SORTED_HTML"
	fi
fi

if command -v csv2xlsx >/dev/null 2>&1; then
    csv2xlsx "$MASTER_CSV" "$SORTED_XLSX"
else
    # Option B fallback: ssconvert (Gnumeric)
    if command -v ssconvert >/dev/null 2>&1; then
        ssconvert "$MASTER_CSV" "$SORTED_XLSX"
    fi
fi

echo "[INFO] Done. Output generated:"
echo " → Master CSV: $MASTER_CSV"
echo " → HTML file:  $SORTED_HTML"
echo " → XLSX file:  $SORTED_XLSX"

# Cleanup
rm -rf "$WORKDIR"
