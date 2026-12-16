# Security policy

Please do not open a public issue for security problems.

Report them privately through GitHub: **Security → Report a vulnerability** on this repository.
You will get an answer within a few days.

## Scope

- The update chain: `appcast.xml`, release archives and their EdDSA signatures.
- The feedback endpoint (`worker/`).
- Anything that makes NowBar send data or run code it should not.

## How updates are protected

Every update archive is signed with an EdDSA key that is not stored in this repository.
NowBar refuses any update whose signature does not match the public key built into the app,
even if the website or a release were replaced.
