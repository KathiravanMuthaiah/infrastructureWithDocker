# 🧩 **Kafka Module – Design Intent**

### Part of the *“Building Infrastructure With Docker”* Series

------

# 1. Architectural Overview

Kafka is a distributed event streaming platform and relies on Zookeeper for broker coordination, controller election, and metadata management (for Kafka 3.x).

In this module, Kafka and Zookeeper are engineered as **two independent container images**, each with its own Dockerfile, lifecycle, health checks, and persistent storage.

This design provides:

- Maximum module isolation
- Clean layering for future scaling
- Ease of swapping implementations
- A structure aligned with real-world platform engineering practices

------

# 3. Design Principles

## 3.1 Modularity

Kafka and Zookeeper run as **self-contained infrastructure units** under:

```
modules/kafka/
```

Each component has:

- Its own Dockerfile
- Its own persistent volume
- Its own health validation
- No dependency on other infra modules

This keeps the series scalable and encourages composition over coupling.

------

## 3.2 Determinism

The module avoids nondeterminism through:

- Pinned Kafka & Zookeeper versions in `.env`
- Custom images built via Dockerfiles (no image drift)
- Repeatable bootstrap with deterministic topic creation
- Reproducible runtime through Makefile orchestration
- Strict startup order enforced in docker-compose

This ensures that Kafka behaves the same on every machine and across all environments.

------

## 3.3 Debuggability

Kafka and Zookeeper images include essential OS debugging utilities:

- `curl`, `ping`, `netstat`, `dig`, `nslookup`
- `lsof`, `iproute2`, `procps`, `htop`
- `less`, `vim`, `nano`

Installed via your standardized:

```
requirements_debug.sh
```

This allows:

- Live debugging inside containers
- Network investigations
- Log inspections
- Environment verification

This mirrors real SRE/debug practices in enterprise environments.

------

## 3.4 Observability

Kafka exposes metrics through a dedicated JMX port, driven by:

```
jmx-exporter/kafka-2_0_0.yml
```

This decision:

- Prepares Kafka for integration with Prometheus
- Ensures continuity when we add Grafana later
- Provides visibility into broker behavior (topics, request latency, consumer lag)

Zookeeper observability starts with “ruok → imok” but can later expand to JMX.

------

## 3.5 Persistence Strategy

Persistent volumes are bind-mounted from:

```
docker-volume/kafka/
docker-volume/zookeeper/
```

Rationale:

- Avoids global Docker volumes
- Provides project-level data ownership
- Allows simple cleanup with `make clean`
- KEEP data across module restarts
- Enables local backups, inspection, or snapshots

This exactly matches the design discipline used across the entire infra series.

------

## 3.6 Operational Lifecycle (Makefile-driven)

Each module follows the **same operational contract**, enabling predictable workflows:

- `init` — prepare environment and build container images
- `up` — start Kafka + Zookeeper
- `test` — run smoke tests via `test_health.sh`
- `topics-init` — create repeatable topic taxonomy
- `down` — stop infrastructure
- `clean` — remove data upon confirmation

This consistent UX enables repeatability, automation, and easy onboarding.

------

# 4. Component-Level Intent

------

## 4.1 Kafka (Broker)

### Goals

- Provide a stable, reproducible Kafka broker instance for:
  - Local development
  - CDC pipelines
  - Event sourcing experiments
  - Microservices communication
- Allow developers to learn Kafka operational behavior firsthand.

### Key Design Decisions

| Area          | Decision                                         |
| ------------- | ------------------------------------------------ |
| Image         | Custom `Dockerfile.kafka`                        |
| Debugging     | Includes debug tools via `requirements_debug.sh` |
| Config        | Driven by `.env`                                 |
| Storage       | Bind-mount under `docker-volume/kafka/`          |
| Health        | Validated through topic listing                  |
| Observability | JMX exporter enabled via config file             |

### Why Custom Dockerfile?

- Cluster behavior evolves with tight coupling to Kafka configs
- Debug and introspection tools help diagnose local failures
- Consistency across the series: all modules have custom Dockerfiles

------

## 4.2 Zookeeper

### Goals

- Provide a transparent metadata and coordination layer
- Maintain compatibility with Kafka 3.x
- Enable clean migration to KRaft mode in later modules

### Key Design Decisions

| Area      | Decision                                    |
| --------- | ------------------------------------------- |
| Image     | Custom `Dockerfile.zookeeper`               |
| Health    | `echo ruok                                  |
| Storage   | Bind-mount under `docker-volume/zookeeper/` |
| Debugging | Same debug toolset as Kafka                 |

### Why Separate Dockerfile?

- Clear ownership of Zookeeper configs
- Easier transition to multi-node ensembles later
- Avoid opaque vendor image behaviors
- Keeps module symmetrical and predictable

------

# 5. Health & Testing Strategy

The module uses a **layered testing strategy**, implemented in:

```
scripts/test_health.sh
```

### Health Layers

| Layer     | Check                     | Rationale                             |
| --------- | ------------------------- | ------------------------------------- |
| Docker    | Container `healthy` state | Ensures service has booted correctly  |
| Zookeeper | `ruok → imok`             | Validates metadata layer is alive     |
| Kafka     | `kafka-topics.sh --list`  | Ensures Kafka is reachable internally |
| Combined  | Topic init script         | Validates CLI and network functioning |

This layered approach reduces false-positive signals during startup.

------

# 6. Topic Initialization Intent

`init/init-topics.sh` defines an **idempotent event taxonomy** inspired by real applications:

- `transaction_events`
- `account_changes`
- `audit_logs`
- `document_uploaded`
- `metrics.service_health`
- `metrics.db_health`
- `metrics.kafka_health`

Each topic is created with defined partitions.

Design rationale:

- Prevent accidental auto-creation
- Teach controlled topic provisioning
- Provide common streams for higher modules (CDC, processors)
- Enforce a more realistic local development experience

------

# 7. Networking Intent

Each service runs on a dedicated Docker bridge network (e.g., `kafka_net`).

Design reasons:

- Avoid cross-module interference
- Secure logical isolation
- Reusable network names between modules
- Predictable service hostnames (`kafka-broker` for Kafka, etc.)

------

# 8. Future Expansion

The module is intentionally engineered to evolve into:

- Multi-broker Kafka clusters
- Multi-node Zookeeper ensembles
- SSL/TLS-enabled brokers
- SASL authentication
- Topic-level ACL management
- Metrics integration with Prometheus + Grafana
- Integration with Debezium, Kafka Connect, Schema Registry
- Kubernetes deployments (StatefulSets)
- Kafka Streams-based learning modules

The design choices prepare for all these expansions without breaking existing behavior.

------

# 9. Conclusion

This Kafka module is not a demo setup — it is a **foundation block** for a much larger, real-world infrastructure ecosystem.

Its design goals are:

- Deterministic
- Debuggable
- Observable
- Modular
- Reusable
- Realistic

It mirrors how real teams build their local infrastructure stacks, and fits perfectly into the overall goal of this series: **empowering readers to build independent, production-inspired infrastructure components from scratch.**