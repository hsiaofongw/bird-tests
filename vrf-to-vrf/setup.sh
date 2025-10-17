#!/bin/bash

docker network disconnect stub bird1


pidBird1=$(docker inspect bird1 --format '{{.State.Pid}}')


echo "Bird1 PID: $pidBird1"

ip l add veth1 netns $pidBird1 type veth peer name veth2 netns $pidBird1

docker exec bird1 ip l add vrf101 type vrf table 101
docker exec bird1 ip l add vrf102 type vrf table 102

docker exec bird1 ip link set vrf101 up
docker exec bird1 ip link set vrf102 up

docker exec bird1 ip l set veth1 master vrf101
docker exec bird1 ip l set veth2 master vrf102

docker exec bird1 ip l set veth1 up
docker exec bird1 ip l set veth2 up

docker exec bird1 ip addr add 10.1.9.1 peer 10.1.9.2 dev veth1
docker exec bird1 ip addr add 10.1.9.2 peer 10.1.9.1 dev veth2

docker exec bird1 ip addr add 2001:db8:1::1/64 dev veth1
docker exec bird1 ip addr add 2001:db8:2::1/64 dev veth2

nsenter --net=$(docker inspect bird1 --format {{.NetworkSettings.SandboxKey}}) sysctl -w net.ipv4.tcp_l3mdev_accept=1
nsenter --net=$(docker inspect bird1 --format {{.NetworkSettings.SandboxKey}}) sysctl -w net.ipv4.udp_l3mdev_accept=1
