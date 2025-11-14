#!/usr/bin/env bash
set -euo pipefail

# Ensure NVIDIA OpenCL ICD is visible to the ocl-icd loader
if [ ! -e /etc/OpenCL/vendors/nvidia.icd ]; then
  mkdir -p /etc/OpenCL/vendors
  echo 'libnvidia-opencl.so.1' > /etc/OpenCL/vendors/nvidia.icd
fi

# (Optional but handy) print a one-line sanity message
if command -v nvidia-smi >/dev/null 2>&1; then
  echo "[entrypoint] nvidia-smi OK: $(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader | head -n1)"
fi

# If user gave no args, show a helpful message and exit non-zero
if [ $# -eq 0 ]; then
  echo "[entrypoint] No arguments given. Example:"
  echo "  SRBMiner-MULTI --list-devices"
  echo "  SRBMiner-MULTI --algorithm progpow_telestai --pool host:port --wallet WALLET --tls true"
  exit 2
fi

# If the first token is "bash" or "sh", drop to shell for debugging
case "${1:-}" in
  bash|sh) exec "$@";;
esac

# If the first token starts with '-', treat everything as SRBMiner args
if [[ "${1:-}" == -* ]]; then
  echo "Running /usr/local/bin/SRBMiner-MULTI $@"
  /usr/local/bin/SRBMiner-MULTI "$@"
  exit $? 
fi

# Otherwise, run whatever the user asked explicitly
echo "[entrypoint] running: $@"
"$@"

