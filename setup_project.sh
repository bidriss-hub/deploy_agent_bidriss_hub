#!/usr/bin/bash

# ===== INPUT =====
echo "Enter project name suffix:"
read input

PROJECT="attendance_tracker_${input}"
ARCHIVE="${PROJECT}_archive.tar.gz"

# ===== TRAP FUNCTION =====
cleanup() {
    echo ""
    echo "⚠️  Script interrupted. Archiving current project..."

    if [ -d "$PROJECT" ]; then
        tar -czf "$ARCHIVE" "$PROJECT"
        rm -rf "$PROJECT"
        echo "📦 Archived as $ARCHIVE and removed incomplete directory."
    fi

    exit 1
}

trap cleanup SIGINT


# ===== CREATE STRUCTURE =====
echo "Creating project structure..."

mkdir -p "$PROJECT/Helpers"
mkdir -p "$PROJECT/reports"

touch "$PROJECT/attendance_checker.py"
touch "$PROJECT/Helpers/assets.csv"
touch "$PROJECT/Helpers/config.json"
touch "$PROJECT/reports/reports.log"


# ===== DEFAULT FILE CONTENT =====

cat > "$PROJECT/Helpers/config.json" <<EOF
{
    "warning": 75,
    "failure": 50
}
EOF

echo "id,name" > "$PROJECT/Helpers/assets.csv"
echo "Log initialized" > "$PROJECT/reports/reports.log"

cat > "$PROJECT/attendance_checker.py" <<EOF
import json

with open("Helpers/config.json") as f:
    config = json.load(f)

print("Warning threshold:", config["warning"])
print("Failure threshold:", config["failure"])
EOF


# ===== CONFIGURATION PROMPT =====
echo ""
read -p "Do you want to update attendance thresholds? (y/n): " choice

if [[ "$choice" == "y" || "$choice" == "Y" ]]; then
    read -p "Enter Warning threshold (default 75): " warn
    read -p "Enter Failure threshold (default 50): " fail

    warn=${warn:-75}
    fail=${fail:-50}

    sed -i "s/\"warning\": [0-9]*/\"warning\": $warn/" "$PROJECT/Helpers/config.json"
    sed -i "s/\"failure\": [0-9]*/\"failure\": $fail/" "$PROJECT/Helpers/config.json"

    echo "✔ Thresholds updated."
else
    echo "Using default thresholds."
fi


# ===== HEALTH CHECK =====
echo ""
echo "Running system health check..."

if python3 --version >/dev/null 2>&1; then
    echo "✔ Python3 detected."
else
    echo "⚠️ Python3 is NOT installed."
fi


# ===== STRUCTURE CHECK =====
echo ""
echo "Validating directory structure..."

if [[ -f "$PROJECT/attendance_checker.py" &&
      -f "$PROJECT/Helpers/assets.csv" &&
      -f "$PROJECT/Helpers/config.json" &&
      -f "$PROJECT/reports/reports.log" ]]; then
    echo "✔ Structure verified."
else
    echo "❌ Structure invalid."
fi

echo ""
echo "✅ Project setup complete: $PROJECT"

