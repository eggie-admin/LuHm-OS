#!/usr/bin/env python3
"""Verify a locally downloaded, pinned Edge Gallery text-skill release."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import tempfile
from pathlib import Path
from typing import Any

MANIFEST_KEYS = {
    "schema", "package", "version", "releaseSequence", "sourceRef",
    "payloadPath", "payloadSha256", "rollbackOf", "signature",
}
SIGNATURE_KEYS = {"algorithm", "keyId", "sigHex"}
HEX_64 = re.compile(r"[0-9a-f]{64}\Z")
HEX_40 = re.compile(r"[0-9a-f]{40}\Z")
VERSION = re.compile(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\Z")
PAYLOAD_PATH = "SKILL.md"
MAX_MANIFEST_BYTES = 16_384
MAX_PAYLOAD_BYTES = 32_768


def _unique_object(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
    result: dict[str, Any] = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("RED_DUPLICATE_JSON_KEY")
        result[key] = value
    return result


def _canonical_json(data: dict[str, Any]) -> bytes:
    return json.dumps(data, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def _run_openssl(args: list[str], *, timeout: int = 5) -> bytes:
    try:
        result = subprocess.run(
            ["openssl", *args],
            check=False,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=timeout,
        )
    except (OSError, subprocess.TimeoutExpired) as exc:
        raise ValueError("RED_OPENSSL_UNAVAILABLE_OR_TIMEOUT") from exc
    if result.returncode:
        raise ValueError("RED_SIGNATURE_VERIFICATION_FAILED")
    return result.stdout


def public_key_fingerprint(public_key: Path) -> str:
    if public_key.is_symlink() or not public_key.is_file():
        raise ValueError("RED_PUBLIC_KEY_FILE")
    der = _run_openssl(["pkey", "-pubin", "-in", str(public_key), "-outform", "DER"])
    return hashlib.sha256(der).hexdigest()


def verify_release(
    manifest_path: Path,
    skill_dir: Path,
    public_key: Path,
    *,
    expected_key_sha256: str,
    current_sequence: int = 0,
) -> dict[str, Any]:
    if not HEX_64.fullmatch(expected_key_sha256):
        raise ValueError("RED_EXPECTED_KEY_FINGERPRINT")
    if type(current_sequence) is not int or current_sequence < 0:
        raise ValueError("RED_CURRENT_SEQUENCE")
    if manifest_path.is_symlink() or not manifest_path.is_file():
        raise ValueError("RED_MANIFEST_FILE")
    if manifest_path.stat().st_size > MAX_MANIFEST_BYTES:
        raise ValueError("RED_MANIFEST_SIZE")
    raw = manifest_path.read_bytes()
    if not raw or len(raw) > MAX_MANIFEST_BYTES:
        raise ValueError("RED_MANIFEST_SIZE")
    try:
        manifest = json.loads(raw.decode("utf-8"), object_pairs_hook=_unique_object)
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise ValueError("RED_MANIFEST_JSON") from exc
    if not isinstance(manifest, dict) or set(manifest) != MANIFEST_KEYS:
        raise ValueError("RED_MANIFEST_FIELDS")
    if manifest["schema"] != "luhmOs.edgeGallerySkillRelease.v1" or manifest["package"] != "LuHmOS":
        raise ValueError("RED_MANIFEST_IDENTITY")
    if not isinstance(manifest["version"], str) or not VERSION.fullmatch(manifest["version"]):
        raise ValueError("RED_RELEASE_VERSION")
    sequence = manifest["releaseSequence"]
    if type(sequence) is not int or sequence <= current_sequence:
        raise ValueError("RED_RELEASE_SEQUENCE")
    if not isinstance(manifest["sourceRef"], str) or not HEX_40.fullmatch(manifest["sourceRef"]):
        raise ValueError("RED_SOURCE_REF")
    if manifest["payloadPath"] != PAYLOAD_PATH:
        raise ValueError("RED_PAYLOAD_PATH")
    expected_payload_hash = manifest["payloadSha256"]
    if not isinstance(expected_payload_hash, str) or not HEX_64.fullmatch(expected_payload_hash):
        raise ValueError("RED_PAYLOAD_HASH")
    rollback_of = manifest["rollbackOf"]
    if rollback_of is not None and (
        not isinstance(rollback_of, str)
        or not HEX_64.fullmatch(rollback_of)
        or rollback_of != expected_payload_hash
    ):
        raise ValueError("RED_ROLLBACK_TARGET")
    signature = manifest["signature"]
    if not isinstance(signature, dict) or set(signature) != SIGNATURE_KEYS:
        raise ValueError("RED_SIGNATURE_FIELDS")
    if signature["algorithm"] != "Ed25519" or signature["keyId"] != "sha256:" + expected_key_sha256:
        raise ValueError("RED_SIGNATURE_KEY_ID")
    if not isinstance(signature["sigHex"], str) or not re.fullmatch(r"[0-9a-f]{128}", signature["sigHex"]):
        raise ValueError("RED_SIGNATURE_ENCODING")
    if public_key_fingerprint(public_key) != expected_key_sha256:
        raise ValueError("RED_PUBLIC_KEY_FINGERPRINT")

    payload = skill_dir.resolve(strict=True) / PAYLOAD_PATH
    if payload.is_symlink() or not payload.is_file():
        raise ValueError("RED_PAYLOAD_FILE")
    if payload.stat().st_size > MAX_PAYLOAD_BYTES:
        raise ValueError("RED_PAYLOAD_SIZE")
    payload_bytes = payload.read_bytes()
    if not payload_bytes or len(payload_bytes) > MAX_PAYLOAD_BYTES:
        raise ValueError("RED_PAYLOAD_SIZE")
    try:
        payload_bytes.decode("utf-8")
    except UnicodeDecodeError as exc:
        raise ValueError("RED_PAYLOAD_ENCODING") from exc
    if hashlib.sha256(payload_bytes).hexdigest() != expected_payload_hash:
        raise ValueError("RED_PAYLOAD_HASH_MISMATCH")

    signed_fields = {key: value for key, value in manifest.items() if key != "signature"}
    with tempfile.TemporaryDirectory(prefix="luhm-edge-gallery-verify-") as temp_dir:
        signed_path = Path(temp_dir) / "manifest.signed.json"
        signature_path = Path(temp_dir) / "manifest.sig"
        signed_path.write_bytes(_canonical_json(signed_fields))
        signature_path.write_bytes(bytes.fromhex(signature["sigHex"]))
        _run_openssl([
            "pkeyutl", "-verify", "-pubin", "-inkey", str(public_key),
            "-rawin", "-in", str(signed_path), "-sigfile", str(signature_path),
        ])
    return {
        "version": manifest["version"],
        "releaseSequence": sequence,
        "sourceRef": manifest["sourceRef"],
        "payloadSha256": expected_payload_hash,
        "rollback": rollback_of is not None,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, required=True)
    parser.add_argument("--skill-dir", type=Path, required=True)
    parser.add_argument("--public-key", type=Path, required=True)
    parser.add_argument("--expected-key-sha256", required=True)
    parser.add_argument("--current-sequence", type=int, default=0)
    args = parser.parse_args()
    try:
        result = verify_release(
            args.manifest,
            args.skill_dir,
            args.public_key,
            expected_key_sha256=args.expected_key_sha256,
            current_sequence=args.current_sequence,
        )
    except (OSError, ValueError) as exc:
        parser.exit(1, f"verification failed: {exc}\n")
    print(
        "VERIFIED locally; no network or Gallery receiver proof "
        f"(version={result['version']} sequence={result['releaseSequence']} "
        f"payloadSha256={result['payloadSha256']} rollback={result['rollback']})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
