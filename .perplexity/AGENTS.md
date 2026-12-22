# Repository Guidelines

## Security & Configuration

Do not commit credentials or populated local environment files. Keep secrets in the documented local env files and provide only placeholder values in examples. Avoid weakening VPN checks or exposing credentials in image build output.

## Communication Guidelines

- Write code and code comments in English. This rule covers only code and code comments.
- Use Russian for everything addressed to the user: messages, review and working documents under `.perplexity/`, and `README.md`.

## Documentation

- Keep feature specs and implementation plans local under `.perplexity/`. Use `.perplexity/superpowers/specs/` and `.perplexity/superpowers/plans/` for Superpowers documents. These are working documents for implementation. After release, the code is the source of truth for feature behavior.
- Record lasting decisions and principles in ADRs, PDRs, or DDRs. Store these records in the tracked `docs/` directory.

## GitHub CLI

- Use `gh` for GitHub and pull request operations. The container entrypoint exports `GH_TOKEN` from `/run/secrets/agent.env` to the process started by `docker run` and calls `gh auth setup-git` to configure the Git credential helper.
- The Herdr bridge in `.perplexity/herdr.mk` launches through `docker exec`, which starts with the container's configured environment. Use an inherited `GH_TOKEN` when available. Otherwise read only that entry from `/run/secrets/agent.env` and pass it to the command environment. Verify access with `gh repo view` before starting an interactive login.
- Keep the token in the command environment and out of logs, command arguments, and repository files. Use the same environment with `gh auth git-credential` for HTTPS Git authentication. If `origin` uses SSH, set an HTTPS push URL for the Git invocation with `git -c remote.origin.pushurl=https://github.com/OWNER/REPO.git push -u origin HEAD`.

# Command output (RTK)

Prefix supported commands with `rtk` to condense stdout/stderr before reading it:
- Git & CI: `rtk git` (status, diff, log, push, pull), `rtk gh` (pr, run, issue)
- Go: `rtk go` (test, build, vet), `rtk golangci-lint`
- PHP: `rtk php`, `rtk composer`, `rtk phpunit`, `rtk pest`, `rtk phpstan`, `rtk artisan`
- Node & Vue: `rtk npm`, `rtk pnpm`, `rtk npx`, `rtk vitest`, `rtk jest`, `rtk tsc`, `rtk playwright`
- Docker: `rtk docker` (ps, logs, build, compose)

Rules:
- Batch related commands into one shell call to avoid extra turns.
- Treat condensed output as the complete result; do not re-run raw commands just to see full logs.
- For GitLab CI (`glab` or custom scripts), run raw commands directly (not supported by `rtk`).
- Re-run without `rtk` (or via `rtk bypass <cmd>`) only if output is empty when data was expected, garbled, or contradicts the exit code.

## Project

- Builds base PHP images (alpine; `cli`, `fpm`) and pushes to `ghcr.io/kuaukutsu/php:<ver>-<cli|fpm>` plus `<patch>-<cli|fpm>`.
- Plain `docker buildx build --target cli|fpm --build-arg PHP_VERSION --build-arg VARIANT ./php` in both Makefile and CI; bake was considered and rejected as unnecessary. Base image `php:<ver>-<variant>-alpine`, alpine not pinned.
- `php/Dockerfile` has stages `base -> cli | fpm`; per-version stack differences go into extra stages, not separate directories.
- CI (`.github/workflows/docker-image.yml`) builds 8.3–8.5 on release, weekly, and manually; arm64 via QEMU (native runners deliberately postponed). 8.1/8.2 are not in CI.
- Review notes live in `.perplexity/review/`.
