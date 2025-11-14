# srbminer-multi-cuda
Docker file for srbminer

Build with:

docker build -t w2vy/srbminer:2.9.8 .

docker run -it --rm \
  --name srbminer \
  --runtime=nvidia \
  --ipc=host \
  -e NVIDIA_VISIBLE_DEVICES=all \
  -e NVIDIA_DRIVER_CAPABILITIES=compute,utility \
  -v "$PWD/srbminer:/work" \
  w2vy/srbminer:2.9.8 \
  --algorithm <algo> \
  --pool <pool url>:<port> \
  --wallet <wallet>.<worker> \
  --tls true \
  --gpu-boost 0

