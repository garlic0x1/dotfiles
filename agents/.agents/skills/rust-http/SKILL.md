---
name: rust-http
description: Use when writing or modifying HTTP server in Rust
---

# Rust HTTP

## Tech Stack

Use `axum`, `tower`, and `thiserror`

## Factoring

Define all routes in a single file. `server.rs` should have an async
function `serve` and all routers should be constructed in the same
module. This makes it easy for a human to see the surface.
