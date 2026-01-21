#!/bin/bash
# ----------------------------
# Basic system update + Docker
# ----------------------------
yum update -y
amazon-linux-extras install docker -y
service docker start
usermod -a -G docker ec2-user
systemctl enable docker

# ----------------------------
# Directories for configs
# ----------------------------
mkdir -p /home/ec2-user/prometheus /home/ec2-user/loki /home/ec2-user/promtail

# ----------------------------
# Prometheus config
# ----------------------------
cat <<EOF >/home/ec2-user/prometheus/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'node-exporter'
    static_configs:
      - targets: ['localhost:9100']
EOF

# ----------------------------
# Loki config
# ----------------------------
cat <<EOF >/home/ec2-user/loki/loki-config.yml
auth_enabled: false
server:
  http_listen_port: 3100
  grpc_listen_port: 9095
ingester:
  lifecycler:
    ring:
      kvstore:
        store: inmemory
      replication_factor: 1
  chunk_idle_period: 5m
  max_chunk_age: 1h
  chunk_target_size: 1048576
schema_config:
  configs:
    - from: 2020-10-24
      store: boltdb
      object_store: filesystem
      schema: v11
      index:
        prefix: index_
        period: 24h
storage_config:
  boltdb:
    directory: /home/ec2-user/loki/index
  filesystem:
    directory: /home/ec2-user/loki/chunks
limits_config:
  enforce_metric_name: false
  reject_old_samples: true
EOF

# ----------------------------
# Promtail config
# ----------------------------
cat <<EOF >/home/ec2-user/promtail/promtail-config.yml
server:
  http_listen_port: 9080
  grpc_listen_port: 0

positions:
  filename: /tmp/positions.yaml

clients:
  - url: http://localhost:3100/loki/api/v1/push

scrape_configs:
  - job_name: system
    static_configs:
      - targets:
          - localhost
        labels:
          job: varlogs
          __path__: /var/log/*.log
EOF

# ----------------------------
# Run Docker containers
# ----------------------------

# Node Exporter
docker run -d --name node-exporter --restart unless-stopped -p 9100:9100 prom/node-exporter

# Prometheus
docker run -d --name prometheus --restart unless-stopped \
  -p 9090:9090 \
  -v /home/ec2-user/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml \
  prom/prometheus

# Loki
docker run -d --name loki --restart unless-stopped \
  -p 3100:3100 \
  -v /home/ec2-user/loki/loki-config.yml:/etc/loki/local-config.yaml \
  grafana/loki:2.8.2

# Promtail
docker run -d --name promtail --restart unless-stopped \
  -v /var/log:/var/log \
  -v /home/ec2-user/promtail/promtail-config.yml:/etc/promtail/config.yml \
  grafana/promtail:2.8.2 -config.file=/etc/promtail/config.yml

# Grafana
docker run -d --name grafana --restart unless-stopped \
  -p 3000:3000 grafana/grafana