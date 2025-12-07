1. # 1. Purpose

   This module must provide a **fully self-contained Kafka + Zookeeper infrastructure**, engineered as an **independent, reusable component** that can be used:

   - Standalone for local development
   - As an infra block in other projects
   - As the event backbone of the wider series (Debezium, telemetry, CDC, etc.)

   The module should reflect **real-world Kafka platform engineering practices**, not demo-level shortcuts.

   ------

   # 2. Functional Requirements

   ### 2.1 Kafka Broker

   The Kafka broker must:

   - Run from a **custom Dockerfile** (`Dockerfile.kafka`)
   - Use **pinned Kafka version** (no `latest`)
   - Accept configuration from `.env` (broker id, listeners, ports)
   - Store logs in bind-mounted storage `docker-volume/kafka/`
   - Expose JMX metrics over a configurable port
   - Allow creation / listing of topics via CLI

   ### 2.2 Zookeeper Node

   The Zookeeper node must:

   - Run from a **custom Dockerfile** (`Dockerfile.zookeeper`)
   - Use a **pinned Zookeeper version**
   - Store state in `docker-volume/zookeeper/`
   - Expose a health command (`ruok` → `imok`)
   - Be reachable internally by the Kafka broker via `ZOOKEEPER_CLIENT_PORT`

   ### 2.3 Debugging and Diagnostics

   Both Kafka and Zookeeper images must:

   - Include debugging tools installed via `requirements_debug.sh`
   - Provide utilities such as:
     - `curl`
     - `net-tools` (netstat, ifconfig)
     - `dnsutils` (dig, nslookup)
     - `iproute2`
     - `lsof`
     - `procps` (ps, top)
     - `htop`
   - Allow interactive troubleshooting through `docker exec`

   This ensures troubleshooting parity across all modules in the series.

   ### 2.4 Observability (JMX Exporter)

   Kafka must provide:

   - A dedicated JMX port (e.g., 9404)

   - A mounted ruleset file under:

     ```
     jmx-exporter/kafka-2_0_0.yml
     ```

   - Prometheus-scrapable metrics for:

     - Broker health
     - Controller stats
     - Request latency
     - Topic partition metrics
     - Consumer lag (where JMX exposes applicable metrics)

   Zookeeper may add JMX later but is not required at this stage.

   ------

   # 3. Non-Functional Requirements

   ### 3.1 Determinism

   - All versions must be explicitly defined in `.env`
   - No floating tags or dynamic versions
   - Startup sequence must always follow: Zookeeper → Kafka

   ### 3.2 Isolation

   - The module must run completely inside:

     ```
     modules/kafka/
     ```

   - All data must be stored inside this module under:

     ```
     docker-volume/kafka/
     docker-volume/zookeeper/
     ```

   - Docker Compose must create/attach to an isolated network for this module
      (default: `kafka_net`)

   ### 3.3 Portability

   - Only requires Docker and Docker Compose
   - No external dependencies
   - All configuration is file-based and environment-driven
   - Must run on Linux, macOS, and Windows WSL2 without changes

   ### 3.4 Security Basics

   - `.env` must not be committed
   - `.env.example` defines safe defaults
   - No plaintext secrets are required at this stage
   - Future-ready for SSL/mTLS and SASL authentication

   ### 3.5 Debuggability

   - Makefile must expose commands for:
     - `build`, `up`, `down`, `logs`, `ps`, `restart`
     - `topics-init` (init-topics.sh)
     - `topics-list`
     - `test`
     - `clean`
   - Test script (`test_health.sh`) must validate:
     - Docker health status
     - Zookeeper "ruok → imok"
     - Kafka topic listing capability

   ### 3.6 Reusability

   - The module must be importable by any project
   - Clear boundaries ensure:
     - No shared volumes
     - No shared networks
     - No cross-module leakage

   ------

   # 4. Developer Experience Requirements

   ### 4.1 Easy Initialization

   Running:

   ```
   make init
   ```

   must:

   1. Copy `.env.example` → `.env`
   2. Create volume directories
   3. Pull/build images via Compose
   4. Validate environment sanity

   ### 4.2 Easy Startup

   Running:

   ```
   make up
   ```

   must:

   - Start Zookeeper first
   - Then Kafka after Zookeeper passes health checks
   - Leave containers running in the background

   ### 4.3 Easy Smoke Test

   Running:

   ```
   make test
   ```

   must verify:

   - Container health
   - Zookeeper sanity (`imok`)
   - Kafka topic listing

   ### 4.4 Topic Management

   The module must support:

   ```
   make topics-init
   make topics-list
   ```

   `init-topics.sh` creates idempotent topics defined in the script (banking-style event taxonomy).

   ### 4.5 Data Reset

   Running:

   ```
   make clean
   ```

   must:

   - Stop containers

   - Ask for confirmation

   - Delete only:

     ```
     docker-volume/kafka/
     docker-volume/zookeeper/
     ```

   ------

   # 5. Integration Requirements (Future-Ready)

   Although this module is self-contained, it must be designed to integrate with:

   ### 5.1 Debezium (CDC)

   Kafka must be suitable to receive CDC streams from PostgreSQL.

   ### 5.2 Prometheus

   Exposed Kafka JMX metrics must be scrapable via Prometheus in a later module.

   ### 5.3 Grafana

   Metrics must be visualizable once the Prometheus module arrives.

   ### 5.4 Microservices

   Kafka listeners running on:

   ```
   PLAINTEXT://kafka-broker:9092
   ```

   must be reachable by producer/consumer modules.

   ------

   # 6. Constraints

   - Must follow the **canonical scaffold** used in the series
   - Must not introduce non-deterministic behavior
   - Must avoid hidden dependencies
   - Must fully isolate Kafka from other modules
   - Must be safe to remove, redeploy, and reuse in different environments

   ------

   # 7. Acceptance Criteria

   The module is **acceptable** when all the following hold:

   ### ✔ Kafka image build succeeds using Dockerfile.kafka

   ### ✔ Zookeeper image build succeeds using Dockerfile.zookeeper

   ### ✔ `make init → make up → make test` passes without errors

   ### ✔ `init-topics.sh` creates the predefined topics idempotently

   ### ✔ Metrics exposed on JMX port via JMX exporter

   ### ✔ No references to any other infra module

   ### ✔ No secrets committed to git

   ### ✔ Volume folders persist after container shutdown

   ### ✔ Logs and CLI tools work inside both containers

   ### ✔ Running `make down` restores system to a clean state

   Once all above are validated, the module is ready for use and inclusion in the Docker Infra Series.
