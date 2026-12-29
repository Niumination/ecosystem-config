#!/usr/bin/env python3
"""Verify an encrypted credential bundle against its MANIFEST.txt.

Decrypts a symmetrically-encrypted .tar.gz.gpg to a private temp file,
hashes every member in memory and compares to MANIFEST.txt entries
(format: ``path | mode | owner | sha256``). Prints counts and mismatching
names only — never file contents or secret values. The plaintext temp is
deleted in `finally`.

Usage: verify-cred-bundle.py <bundle.gpg> <passphrase-file>
Exit: 0 = all matched, 1 = decrypt/manifest failure, 2 = hash mismatch.
"""
import hashlib
import os
import subprocess
import sys
import tarfile
import tempfile


def main() -> int:
    bundle, passfile = sys.argv[1], sys.argv[2]
    fd, tmp = tempfile.mkstemp(prefix="verify-creds-", suffix=".tar.gz")
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, "wb") as out:
            r = subprocess.run(
                ["gpg", "--batch", "--quiet", "--pinentry-mode", "loopback",
                 "--passphrase-file", passfile, "-d", bundle],
                stdout=out, stderr=subprocess.PIPE)
        if r.returncode != 0:
            print("DECRYPT FAILED")
            return 1
        tf = tarfile.open(tmp, "r:gz")
        members = {m.name: m for m in tf.getmembers()}
        man_member = members.get("./MANIFEST.txt") or members.get("MANIFEST.txt")
        if man_member is None:
            print("NO MANIFEST")
            return 1
        man = tf.extractfile(man_member).read().decode()
        entries = []
        for line in man.splitlines():
            if line.startswith("#") or not line.strip():
                continue
            p = [x.strip() for x in line.split("|")]
            if len(p) >= 4:
                entries.append((p[0], p[3]))
        ok, bad = 0, []
        for path, sha in entries:
            m = members.get("./" + path) or members.get(path)
            if m is None:
                bad.append(path + " (MISSING)")
                continue
            if hashlib.sha256(tf.extractfile(m).read()).hexdigest() == sha:
                ok += 1
            else:
                bad.append(path)
        print(f"manifest_entries={len(entries)} matched={ok} mismatched={len(bad)}")
        for b in bad:
            print("BAD:", b)
        return 0 if not bad else 2
    finally:
        try:
            os.unlink(tmp)
        except OSError:
            pass


if __name__ == "__main__":
    sys.exit(main())
