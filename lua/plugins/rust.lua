-- Rust (lang.rust): rust-analyzer comes from rustup, not Mason (`rustup component add rust-analyzer rust-src`; the
-- ~/.cargo/bin proxy alone passes LazyVim's PATH check but cannot start). Clippy on save, the way golangci-lint, ruff
-- and eslint lint the other languages; the extra runs plain `cargo check`.
return {
  "mrcjkb/rustaceanvim",
  opts = {
    server = {
      default_settings = {
        ["rust-analyzer"] = {
          check = { command = "clippy" },
        },
      },
    },
  },
}
