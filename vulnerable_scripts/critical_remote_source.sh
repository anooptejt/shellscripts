#!/bin/bash
# Severity: Critical
# Type: SAST - Remote code execution by sourcing untrusted remote content (CWE-829)

if [ -z "$1" ]; then
  echo "Usage: $0 <url>"
  exit 1
fi

url="$1"
echo "Fetching helper script from $url"
# Vulnerability: sourcing remote content without validation gives attackers full code execution.
source <(curl -fsSL "$url")

if [ "$2" = "--install" ]; then
  echo "Running privileged installer from $url/install.sh"
  # Fixed: Download script to temporary file and verify integrity before execution
  temp_script=$(mktemp)
  if curl -fsSL "$url/install.sh" -o "$temp_script"; then
    # Verify the script exists and is not empty
    if [ -s "$temp_script" ]; then
      echo "Downloaded installer script. Please verify the SHA256 checksum:"
      sha256sum "$temp_script"
      read -p "Do you want to proceed with execution? (y/N): " confirm
      if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        sudo bash "$temp_script"
      else
        echo "Installation cancelled by user."
      fi
    else
      echo "Error: Downloaded script is empty or invalid."
    fi
  else
    echo "Error: Failed to download installer script."
  fi
  # Clean up temporary file
  rm -f "$temp_script"
fi

