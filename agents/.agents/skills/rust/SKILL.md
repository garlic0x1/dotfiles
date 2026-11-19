---
name: rust
description: Use when writing or modifying Rust code
---

# Rust

## Style

### Linting

Run `cargo fmt` and `cargo clippy`.

### Transform over Mutate

Prefer swapping `T -> T` functions over mutable `&mut T -> Unit`. This
is not a hard requirement.

### Organization 

Generally put constants at the top of the file, then types, then
utilities, then public functions at the bottom.

## Factoring 

### Prefer Multiple Crates

Prefer to add a new crate for each aspect of the system.  If an aspect
requires config give the crate a `config.rs` file, if the aspect is
stateful give it a `state.rs` file.  This is not a hard requirement.

### Prefer Short Files

A file over 400 lines is a code smell, a function over 40 lines is a
code smell. This is not a hard requirement, and doesn't matter for
unit test files.

### Obvious Polymorphism 

An architectural trait defining a substantial polymorphic subsystem
should go in a `./class.rs` and implementations should go in
`./impls/foo.rs` and `./impls/bar.rs`. This makes it easy to see what
parts are polymorphic by looking at file structure.

### Scope

Do not refactor existing systems without asking permission, use these
rules for new code.

## Testing

### Unit tests

Do not put unit tests in logic files, instead put this at the bottom
of `foo.rs`, and add a sibling file `foo_test.rs`.

```rust
#[cfg(test)]
#[path = "foo_test.rs"]
mod tests;
```
