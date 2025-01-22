#!/bin/bash

# Exit on any error
set -e

echo "Starting Docker Swarm setup..."

# Initialize Swarm
if ! docker info | grep -q "Swarm: active"; then
    echo "Initializing Docker Swarm..."
    docker swarm init
else
    echo "Swarm is already initialized"
fi

# Create overlay network
echo "Creating overlay network..."
docker network create --driver overlay --attachable app-network || true

# Deploy monitoring stack
echo "Deploying monitoring stack..."
docker stack deploy -c ../configs/docker-compose.yaml app-stack

# Create required directories
mkdir -p /app/data
mkdir -p /data/redis

# Set up node labels
echo "Setting up node labels..."
NODE_ID=$(docker info -f '{{.Swarm.NodeID}}')
docker node update --label-add environment=production $NODE_ID

echo "Swarm setup complete!"
echo "To view services, run: docker service ls"
echo "To view tasks, run: docker stack ps app-stack"
