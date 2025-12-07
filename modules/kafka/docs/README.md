# 🦍 Kafka + Zookeeper Infrastructure Module

### Part of the **“Building Infrastructure With Docker”** Series

This module provides a **fully independent Kafka + Zookeeper setup**, running entirely through Docker Compose, with custom container images, built-in debugging tools, persistent storage, and a uniform Makefile-driven lifecycle.

It is engineered as a reusable unit that can be plugged into any project — local development, microservice testing, CDC pipelines, or upcoming modules in this series.

------

# 📦 What This Module Includes

## ✔ Custom Kafka Image

- Built from `Dockerfile.kafka`
- Version-pinned Kafka distribution
- Debugging tools via `requirements_debug.sh`
- JMX exporter enabled
- Configurable with `.env`

## ✔ Custom Zookeeper Image

- Built from `Dockerfile.zookeeper`
- Version-pinned
- Debugging tools included
- Zookeeper "ruok → imok" check support

## ✔ JMX Exporter (Prometheus-Ready)

- Config file located under:

  ```
  jmx-exporter/kafka-2_0_0.yml
  ```

- Kafka metrics accessible through `KAFKA_JMX_PORT`

## ✔ Bind-Mounted Data Volumes

```
docker-volume/kafka/
docker-volume/zookeeper/
```

Survive container restarts; easy to inspect or delete.

## ✔ Topic Initialization Script

```
init/init-topics.sh
```

Creates an idempotent, banking-style topic taxonomy.

## ✔ Uniform Makefile Lifecycle

```
make init
make build
make up
make test
make topics-init
make topics-list
make down
make clean
```

## ✔ Robust Health + Smoke Test

```
scripts/test_health.sh
```

Checks:

- Zookeeper → `imok`
- Kafka → topic listing
- Container health status
- Network + CLI connectivity

------

# 📁 Folder Structure

```
modules/kafka/
  infra/
    docker-compose.yml
    Dockerfile.kafka
    Dockerfile.zookeeper
  docker-volume/
    kafka/
    zookeeper/
  init/
    init-topics.sh
  jmx-exporter/
    kafka-2_0_0.yml
  scripts/
    test_health.sh
  .env.example
  Makefile
  Jenkinsfile
  docs/
    README.md
    requirements.md
    design-intent.md
    diagrams/
```

Everything is encapsulated inside this module — nothing leaks outward.

------

# ⚙️ Getting Started

## 1. Move into the module

```
cd modules/kafka
```

## 2. Initialize the environment

```
make init
```

This will:

- Copy `.env.example → .env`
- Create persistent volume folders
- Build Kafka + Zookeeper images
- Pull JMX dependencies if needed

## 3. Start the stack

```
make up
```

## 4. Run the health check

```
make test
```

Expected output:

- Zookeeper responds with `imok`
- Kafka lists topics successfully
- Docker health checks show `healthy`

------

# 🧪 Creating Development Topics

This module includes a realistic event taxonomy.
 Create all topics in one command:

```
make topics-init
```

To list all topics:

```
make topics-list
```

------

# 🛠 Debugging Inside Containers

Since images contain debugging utilities, you can run:

```
docker exec -it kafka-broker bash
docker exec -it zookeeper-bank bash
```

Available tools include:

- `curl`, `dig`, `nslookup`
- `netstat`, `ss`, `ip`
- `lsof`
- `ps`, `top`, `htop`
- `ping`
- `less`, `vim`, `nano`

This dramatically improves troubleshooting during development.

------

# 🧞 Environment Configuration

All runtime configuration comes from:

```
.env
```

Example keys:

```
KAFKA_BROKER_ID=1
KAFKA_LISTENER_PORT=9092
KAFKA_ADVERTISED_LISTENER=PLAINTEXT://kafka-broker:9092

ZOOKEEPER_CLIENT_PORT=2181

KAFKA_JMX_PORT=9404
KAFKA_AUTO_CREATE_TOPICS=false
```

This ensures:

- No secrets committed
- Easy reconfiguration
- Predictable cluster behavior

------

# 🚦 Makefile Commands (Reference)

| Command            | Description                                     |
| ------------------ | ----------------------------------------------- |
| `make init`        | Prepare `.env`, volumes, and build images       |
| `make build`       | Build custom Kafka & Zookeeper images           |
| `make up`          | Start Kafka + Zookeeper                         |
| `make test`        | Run full health + smoke test                    |
| `make topics-init` | Create predefined topics                        |
| `make topics-list` | List existing topics                            |
| `make logs`        | Tail logs                                       |
| `make down`        | Stop containers                                 |
| `make clean`       | Stop and delete volumes (confirmation required) |

------

# 🔍 Technical Highlights

### 1. Determinism

- No `latest` tags
- Dockerfiles control every dependency
- Runtime driven by `.env`

### 2. Debuggable by Design

Tools installed by `requirements_debug.sh` enable real-world debugging.

### 3. Observability-Ready

JMX exposed for Prometheus modules later in the series.

### 4. Isolated Volumes

Nothing leaks into global Docker volume space.

### 5. Reusable

This module can be copied directly into any development environment.