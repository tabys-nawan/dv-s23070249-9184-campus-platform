# ADR 0002: Two-node k3s and database placement

## Context
The variant requires two-node k3s, self-hosted PostgreSQL, and ClickHouse analytics.

## Decision
Use one control-plane and one private worker. Keep both database StatefulSets on the worker with local-path persistent volume claims; an internal ClusterIP Service exposes each only within the cluster. Run two application replicas on the public server with Traefik ingress.

## Alternatives
Managed databases violate the self-hosting requirement for PostgreSQL. An HA control plane would require more nodes and cost. Network storage could make workload relocation easier but is beyond the minimal lab setup.

## Consequences
The database PVCs were observed Bound, and PostgreSQL, ClickHouse and both application pods Running. This is not high availability: worker loss can take both databases offline, and replica placement on a single server does not protect against server loss. Backups are needed for disaster recovery. HPA target is 70% CPU; actual scale-out evidence is separate.
