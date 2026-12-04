# DeployGuard 360 Security

## Container Hardening

- Non-root application user
- Read-only root filesystem
- Linux capabilities dropped
- No new privileges
- CPU and memory limits
- Localhost-only port binding

## CI Security

- Read-only GitHub token permissions
- Trivy vulnerability scanning
- HIGH and CRITICAL vulnerability gate
- Security report artifacts
- Temporary runner deployment
- Automatic test container cleanup

## Limitations

This is a learning and portfolio project.

The Python HTTP server is not intended for
production internet-facing hosting.

Third-party GitHub Actions use version tags.
Production workflows should pin reviewed commit SHAs.

Security checks do not guarantee that the
application is free from vulnerabilities.
