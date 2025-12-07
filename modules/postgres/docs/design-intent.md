# PostgreSQL Module – Design Intent

## Overview

This module provides a single PostgreSQL instance intended as:

- A reusable DB for local development.
- A base for CDC experiments (e.g., with Debezium in another module).
- A template for how other infrastructure modules in this series are structured.

## Architecture

```mermaid
flowchart LR
    dev[Developer] --> docker[Docker Engine]
    docker --> compose[Docker Compose]
    compose --> pg[PostgreSQL Container]
    pg --> vol[docker-volume data]
