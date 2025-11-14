# CUDA runtime only; host provides the NVIDIA driver via NVIDIA Container Toolkit
FROM nvidia/cuda:12.4.1-runtime-ubuntu22.04

ARG DEBIAN_FRONTEND=noninteractive
# ---- Change these if a filename ever changes upstream ----
ARG SRB_VERSION=2.9.8
# Upstream releases use either tar.xz or tar.gz depending on version
ARG SRB_ASSET=SRBMiner-Multi-2-9-8-Linux.tar.gz
# ---------------------------------------------------------

WORKDIR /opt

# OpenCL ICD loader (needed so the host NVIDIA OpenCL ICD becomes visible in the container)
# clinfo is handy for quick checks
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates wget ocl-icd-libopencl1 clinfo \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/OpenCL/vendors \
 && echo 'libnvidia-opencl.so.1' > /etc/OpenCL/vendors/nvidia.icd

 # Python + NVML bindings
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-pip \
 && pip3 install --no-cache-dir nvidia-ml-py3 \
 && rm -rf /var/lib/apt/lists/*

# Add fanset.py
COPY fanset.py /usr/local/bin/fanset.py
RUN chmod +x /usr/local/bin/fanset.py

# Fetch SRBMiner-Multi
# If you get a 404, check the release page for the exact filename for 2.9.8 and update SRB_ASSET
# https://github.com/doktor83/SRBMiner-Multi/releases/tag/2.9.8
RUN wget -O /tmp/srbminer.tar --progress=dot:giga \
      https://github.com/doktor83/SRBMiner-Multi/releases/download/${SRB_VERSION}/${SRB_ASSET} \
 && if echo "${SRB_ASSET}" | grep -q '\.tar\.xz$'; then tar -xJf /tmp/srbminer.tar -C /opt; else tar -xzf /tmp/srbminer.tar -C /opt; fi \
 && rm /tmp/srbminer.tar

# Make a stable path and binary link
# The extracted dir is usually "SRBMiner-Multi-2-9-8"
RUN set -eux; \
    d="$(find /opt -maxdepth 1 -type d -name 'SRBMiner-*' | head -n1)"; \
    ln -s "$d" /opt/SRBMiner && ln -s "$d/SRBMiner-MULTI" /usr/local/bin/SRBMiner-MULTI

# Add the entrypoint
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod +x /opt/entrypoint.sh

WORKDIR /work
ENTRYPOINT ["/opt/entrypoint.sh"]
# no CMD, so your args go straight to SRBMiner-MULTI via the entrypoint

