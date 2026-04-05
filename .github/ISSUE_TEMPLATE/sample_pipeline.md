---
name: Sample Pipeline
about: Propose a new sample pipeline, integration, or example
title: "[Pipeline] "
labels: enhancement, integration
assignees: ''
---

## Which stacks are involved?

- Stack 1: (e.g., Kafka)
- Stack 2: (e.g., Flink)
- Stack 3: (e.g., ClickHouse)

## What does this pipeline do?

<!-- Describe the data flow end-to-end -->

## Sample data

- [ ] Uses existing e-commerce seed data (customers, orders, products)
- [ ] Uses existing clickstream events from Kafka producer
- [ ] Requires new sample data (describe below)

## Expected output

<!-- What tables, topics, or artifacts are produced? How to verify? -->

## Which recipe should run this?

- Existing recipe: (e.g., `realtime-cdc.env`)
- New recipe needed: (describe profiles)

## Acceptance criteria

- [ ] Pipeline runs end-to-end without manual intervention
- [ ] Output is verifiable via SQL query or UI
- [ ] Documentation or notebook walkthrough included
