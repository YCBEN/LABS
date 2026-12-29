#!/bin/sh
# Run after boot, and again after (re)starting the Cloud node in GNS3.
if docker ps -a --format '{{.Names}}' | grep -q '^otlab-'; then
  echo "STOP: compose lab containers exist (otlab-*). Remove them by name."; exit 1; fi
if ip -br link | grep -qE '^br-(l0|l1|acc)'; then
  echo "STOP: stale compose bridges present (br-l0, br-l1 or br-acc)."; exit 1; fi

ip link show tap0 >/dev/null 2>&1 || sudo ip tuntap add dev tap0 mode tap user "$USER"
sudo ip link set tap0 up
ip -4 addr show tap0 | grep -q 10.250.99.250 || sudo ip addr add 10.250.99.250/24 dev tap0
ip route show 10.250.0.0/16 | grep -q 10.250.99.1 || sudo ip route add 10.250.0.0/16 via 10.250.99.1 dev tap0

ip link show tap2 >/dev/null 2>&1 || sudo ip tuntap add dev tap2 mode tap user "$USER"
sudo ip link set tap2 up promisc on arp off
sudo sysctl -qw net.ipv6.conf.tap2.disable_ipv6=1
ip -br addr show tap0
ip route get 10.250.99.1 | head -1

# 1. Ensure persistent tap1 exists and stays UP in promiscuous mode
ip link show tap1 >/dev/null 2>&1 || sudo ip tuntap add dev tap1 mode tap user "$USER"
sudo ip link set tap1 up promisc on

# 2. Rebuild misp_lab only if misp-nginx is not running with 10.250.30.10
if ! docker inspect -f '{{.State.Running}} {{json .NetworkSettings.Networks}}' misp-docker-misp-nginx-1 2>/dev/null | grep -q 'true.*10.250.30.10'; then
  cd /home/apollo/misp-docker || exit 1
  docker compose stop misp-nginx >/dev/null 2>&1
  docker rm -f misp-docker-misp-nginx-1 >/dev/null 2>&1
  docker network rm misp_lab >/dev/null 2>&1

  docker network create -d macvlan \
    --subnet=10.250.30.0/24 \
    --gateway=10.250.30.1 \
    -o parent=tap1 \
    misp_lab

  docker compose up -d
fi

ip -br addr show tap1
ip -br addr show tap2
