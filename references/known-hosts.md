# Known Audit Hosts

This file is a template. Actual host details, usernames, and SSH key locations should be maintained outside the skill or loaded through environment variables.

## SSH Access Pattern

```bash
source .env 2>/dev/null || true
ssh -i "${AUDIT_SSH_KEY:-~/.ssh/your_audit_key}" ${AUDIT_SSH_USER:+${AUDIT_SSH_USER}@}${AUDIT_SSH_HOST:-<host>}
```

## Adding a New Host

1. Confirm SSH user and host or tailnet address
2. Ensure `openssh-server` is installed on the target if needed
3. Add the chosen public key to the target's `~/.ssh/authorized_keys`
4. Test connectivity before running the audit
5. Store the real details outside this repo or in a local `.env` file
