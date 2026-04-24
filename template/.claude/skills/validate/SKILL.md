---
name: validate
description: Run the full validation suite — lint + tests + Django system check. Use before creating a PR.
user-invokable: true
---

# Validate

Run everything that blocks shipping.

```bash
make lint
make test
make manage CMD="check"
```

Optional (slower, only before launch):

```bash
make e2e
```

If any fails, fix the root cause — do not skip tests or add `# noqa` without justification.
