#!/usr/bin/bash

on_interrupt() {
	echo
	echo "Interrupted. Archiving and cleaning up..."
	if [ -n "${PROJECT_DIR:-}" ] && [ -d "$PROJECT_DIR" ]; then
		tar -czf "${PROJECT_DIR}_archive.tar.gz" "$PROJECT_DIR" || echo "Archive failed"
		rm -rf "$PROJECT_DIR"
		echo "Archived ${PROJECT_DIR}_archive.tar.gz and removed $PROJECT_DIR"
	else
		echo "Nothing to archive."
	fi
	exit 1
}


trap on_interrupt SIGINT

echo "Attendance Tracker Project Factory"

read -p "Enter project identifier (no spaces): " INPUT
if [ -z "$INPUT" ]; then
	echo "Identifier is required. Exiting."
	exit 1
fi

PROJECT_DIR="attendance_tracker_${INPUT}"

if [ -e "$PROJECT_DIR" ]; then
	read -p "$PROJECT_DIR exists. Overwrite? (y/N): " OVER
	case "$OVER" in
		[yY]*) rm -rf "$PROJECT_DIR" ;;
		*) echo "Aborting."; exit 1 ;;
	esac
fi

echo "Creating $PROJECT_DIR ..."
mkdir -p "$PROJECT_DIR/Helpers" "$PROJECT_DIR/reports"
if [ $? -ne 0 ]; then
    echo "Directory creation failed."
    exit 1
fi

# Create simple files
cat > "$PROJECT_DIR/attendance_checker.py" <<'PY'
#!/usr/bin/env python3
print('Attendance checker placeholder')
PY

cat > "$PROJECT_DIR/Helpers/assets.csv" <<'CSV'
student_id,name,attendance_percent
1,Alice,88
2,Bob,67
3,Charlie,45
CSV

cat > "$PROJECT_DIR/Helpers/config.json" <<'JSON'
{
	"thresholds": {
		"warning": 75,
		"failure": 50
	}
}
JSON

touch "$PROJECT_DIR/reports/reports.log"
printf "PNG_PLACEHOLDER" > "$PROJECT_DIR/image.png"

echo "Base project created."

read -p "Update thresholds? (y/N): " UPDATE
if [[ "$UPDATE" =~ ^[Yy] ]]; then
	read -p "Warning threshold (default 75): " WARN
	read -p "Failure threshold (default 50): " FAIL
	WARN=${WARN:-75}
	FAIL=${FAIL:-50}

	# Use Bash regex for numeric validation
	if [[ "$WARN" =~ ^[0-9]+$ && "$FAIL" =~ ^[0-9]+$ ]]; then
		sed -i "s/\"warning\": [0-9]\+/\"warning\": $WARN/" "$PROJECT_DIR/Helpers/config.json"
		sed -i "s/\"failure\": [0-9]\+/\"failure\": $FAIL/" "$PROJECT_DIR/Helpers/config.json"
		echo "Updated config: warning=$WARN, failure=$FAIL"
	else
		echo "Invalid input; thresholds not updated."
	fi
fi

echo "Checking for python3..."
if command -v python3 >/dev/null 2>&1; then
	echo "python3 detected: $(python3 --version)"
else
	echo "Warning: python3 not found"
fi

echo "Setup complete. Project folder: $PROJECT_DIR"
echo "To test the trap: run the script and press Ctrl+C after the project directory is created."

exit 0

