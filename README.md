# REC Framework Public Commitment

This public repository publishes a cryptographic commitment to a private evidence package.

The original archive, readable transcript, and private manifest are intentionally not public. This repository is only a public notice that a specific private manifest hash existed at or before the publication time, and that an OpenTimestamps proof was created for that hash.

## Public Files

- `manifest.public.json`: minimized public commitment.
- `manifest.private.sha256`: SHA-256 commitment for the private manifest.
- `manifest.private.json.ots`: OpenTimestamps proof for the private manifest hash.
- `manifest.private.json.ots.sha256`: checksum for the OpenTimestamps proof file.
- `allowed_signers`: SSH public key used to verify signed Git commits.
- `verify-public.ps1`: public-side verification helper.

## Verify Public Commitment

From this repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\verify-public.ps1
```

The public proof chain is:

```text
manifest.public.json
  -> private_manifest_sha256
  -> manifest.private.sha256
  -> manifest.private.json.ots
```

The private proof chain can only be completed by revealing the matching private manifest and source files. Until then, this repository proves the public commitment, not the source content itself.

## Git Signature Verification

```powershell
git config --local gpg.ssh.allowedSignersFile allowed_signers
git log --show-signature -1
```

If OpenTimestamps is available, the proof can be checked against the digest directly:

```powershell
ots verify -d 94b8e6cbcb3a9d54dbc4b2a8f3530ac1fdd82a16845758b82414df55a7425a1e manifest.private.json.ots
```
