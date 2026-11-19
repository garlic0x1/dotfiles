---
name: rust-config
description: Use when adding or changing a configurable value, a config.rs, a new Rust crate that needs settings, or loading TOML config in Rust
---

# Rust Config

## Pattern

- A crate named `crate-name` should often have a `CrateNameConfig` struct in `src/config.rs`, with immutable values loaded and validated when the toplevel program starts.
- Repositories will generally keep default configs in `./config/program-name.toml`, maybe variants like `./config/program-name-dev.toml` or per-platform configs exist.
- In a multi-crate system, the toplevel crate will have a config that contains all the dependency crate config structs.

## Rules

- Default values are never allowed, everything should be explicitly defined.
- `Option` fields are allowed only when absence means "off" or "not used", like `tls: Option<TlsConfig>`. serde fills a missing `Option` with `None` and TOML has no null, so an omitted key is the only way to write `None`. Never use `Option` as a fallback: no `.unwrap_or(...)` or `.unwrap_or_default()` on config values.

## Example

A crate `project-http` defining a web server might have a config like this:

```rust
// ./crates/project-http/src/config.rs
use std::{net::IpAddr, path::PathBuf};

use serde::Deserialize;

#[derive(Debug, thiserror::Error)]
pub enum ProjectHttpConfigError {
    #[error("static_dir must be absolute: {0}")]
    RelativeStaticDir(PathBuf),
}

#[derive(Debug, Clone, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ProjectHttpConfig {
    pub host: IpAddr,
    pub port: u16,
    pub static_dir: PathBuf,
}

impl ProjectHttpConfig {
    pub fn validate(&self) -> Result<(), ProjectHttpConfigError> {
        if !self.static_dir.is_absolute() {
            return Err(ProjectHttpConfigError::RelativeStaticDir(
                self.static_dir.clone(),
            ));
        }
        Ok(())
    }
}
```

No `#[serde(default)]`, no `impl Default`.

The toplevel crate nests it and validates every section at startup:

```rust
// ./crates/project-toplevel/src/config.rs
use std::path::Path;

use project_http::config::{ProjectHttpConfig, ProjectHttpConfigError};
use serde::Deserialize;

#[derive(Debug, thiserror::Error)]
pub enum ProjectToplevelConfigError {
    #[error("read config: {0}")]
    Read(#[from] std::io::Error),
    #[error("parse config: {0}")]
    Parse(#[from] toml::de::Error),
    #[error("http config: {0}")]
    Http(#[from] ProjectHttpConfigError),
}

#[derive(Debug, Clone, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ProjectToplevelConfig {
    pub http: ProjectHttpConfig,
    // As an example, the toplevel config usually contains a bunch of crate configs:
    // pub database: ProjectDatabaseConfig,
}

impl ProjectToplevelConfig {
    pub fn load(path: &Path) -> Result<Self, ProjectToplevelConfigError> {
        let config: Self = toml::from_str(&std::fs::read_to_string(path)?)?;
        config.validate()?;
        Ok(config)
    }

    pub fn validate(&self) -> Result<(), ProjectToplevelConfigError> {
        self.http.validate()?;
        Ok(())
    }
}
```

and the matching TOML in `./config/project.toml`:

```toml
[http]
host = "127.0.0.1"
port = 8080
static_dir = "/var/project/frontend"
```
