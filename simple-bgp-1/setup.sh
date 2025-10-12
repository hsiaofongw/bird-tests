#!/bin/bash

docker network disconnect stub bird1
docker network disconnect stub bird2

pidBird1=$(docker inspect bird1 --format '{{.State.Pid}}')
pidBird2=$(docker inspect bird2 --format '{{.State.Pid}}')

echo "Bird1 PID: $pidBird1"
echo "Bird2 PID: $pidBird2"

ip l add veth1 netns $pidBird1 type veth peer name veth1 netns $pidBird2

docker exec bird1 ip l set veth1 up
docker exec bird2 ip l set veth1 up

docker exec bird1 ip addr add 10.1.9.1 peer 10.1.9.2 dev veth1
docker exec bird2 ip addr add 10.1.9.2 peer 10.1.9.1 dev veth1

docker exec bird1 ip addr add 2001:db8:1::1/64 dev veth1
docker exec bird2 ip addr add 2001:db8:2::1/64 dev veth1

sleep 1

echo "Pinging Bird2 from Bird1"
docker exec bird1 ping -c 3 10.1.9.2
echo -e "\n\n"

echo "Pinging Bird1 from Bird2"
docker exec bird2 ping -c 3 10.1.9.1
echo -e "\n\n"

echo "Bird1 routes v4"
docker exec bird1 ip route show
echo -e "\n\n"

echo "Bird1 routes v6"
docker exec bird1 ip -6 route show
echo -e "\n\n"

echo "Bird2 routes v4"
docker exec bird2 ip route show
echo -e "\n\n"

echo "Bird2 routes v6"
docker exec bird2 ip -6 route show
echo -e "\n\n"

