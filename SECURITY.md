# Security and publication policy

This repository is a sanitized educational case study. The example addresses and names are invented. Never deploy them unchanged, and never run a script on production without approval, backup, a rollback plan and a test window.

Do not commit passwords, RADIUS secrets, tokens, private keys, CA/NPS backups, real certificates or CSRs, production exports, DNS/internal topology, MACs, serials, employee information or raw logs. The .gitignore is defense in depth, not a guarantee. Review staged files and all Git history, including images and metadata, using a local secret scanner. If an exposed credential is found, revoke/rotate it and remove it from history; merely deleting the file is insufficient.

Do not disable TLS certificate checks or revocation, relax Credential Guard, expose internal services publicly or grant broad password-reset privileges for convenience. Verify image provenance and updates, certificate lifecycle and recovery. Obtain authorization from the organization before public release; publish a private draft first. No license is assigned by this bundle; choose a license only after confirming the right to publish the material.
