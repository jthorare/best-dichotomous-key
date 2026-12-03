# Security

Report a vulnerability privately through GitHub: **Security -> Report a vulnerability** on this repository. Don't open a
public issue. Expect a first answer within a week.

In scope: the web app and API, the worker, the deploy configuration, and bundle signing (a forged or unsigned region
bundle accepted by a client is critical).

What the repo does to keep secrets out: `.gitignore` covers `.env` and dev keys; the tracked pre-commit hook and CI's
gate job run gitleaks (`.gitleaks.toml`); production secrets live only in the VPS `.env` (`deploy/README.md`); the
signing key never leaves AWS KMS.
