"""Ed25519 and payload-bound tests for the offline Edge Gallery verifier."""
import hashlib
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from edgeGalleryUpdateVerify import (
    MAX_MANIFEST_BYTES,
    MAX_PAYLOAD_BYTES,
    _canonical_json,
    public_key_fingerprint,
    verify_release,
)


class EdgeGalleryUpdateVerifyTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = pathlib.Path(self.tmp.name)
        self.private_key = self.root / "test-private.pem"
        self.public_key = self.root / "test-public.pem"
        subprocess.run(
            ["openssl", "genpkey", "-algorithm", "Ed25519", "-out", str(self.private_key)],
            check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        )
        subprocess.run(
            ["openssl", "pkey", "-in", str(self.private_key), "-pubout", "-out", str(self.public_key)],
            check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        )
        self.fingerprint = public_key_fingerprint(self.public_key)
        self.skill_dir = self.root / "skill"
        self.skill_dir.mkdir()
        self.payload = self.skill_dir / "SKILL.md"
        self.payload.write_text("# Receiver-check card\n", encoding="utf-8")
        self.manifest_path = self.root / "manifest.json"
        self.manifest = {
            "schema": "luhmOs.edgeGallerySkillRelease.v1",
            "package": "LuHmOS",
            "version": "0.1.0",
            "releaseSequence": 1,
            "sourceRef": "a" * 40,
            "payloadPath": "SKILL.md",
            "payloadSha256": hashlib.sha256(self.payload.read_bytes()).hexdigest(),
            "rollbackOf": None,
        }
        self.write_signed_manifest()

    def write_signed_manifest(self):
        signed = _canonical_json(self.manifest)
        signed_path = self.root / "signed.json"
        signature_path = self.root / "signature.bin"
        signed_path.write_bytes(signed)
        subprocess.run(
            [
                "openssl", "pkeyutl", "-sign", "-inkey", str(self.private_key),
                "-rawin", "-in", str(signed_path), "-out", str(signature_path),
            ],
            check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        )
        envelope = dict(self.manifest)
        envelope["signature"] = {
            "algorithm": "Ed25519",
            "keyId": "sha256:" + self.fingerprint,
            "sigHex": signature_path.read_bytes().hex(),
        }
        self.manifest_path.write_text(json.dumps(envelope), encoding="utf-8")

    def verify(self, **kwargs):
        return verify_release(
            self.manifest_path, self.skill_dir, self.public_key,
            expected_key_sha256=kwargs.pop("expected_key_sha256", self.fingerprint),
            **kwargs,
        )

    def test_valid_signature_and_payload(self):
        result = self.verify()
        self.assertEqual(result["releaseSequence"], 1)
        self.assertEqual(result["payloadSha256"], self.manifest["payloadSha256"])
        self.assertFalse(result["rollback"])

    def test_tampered_payload_and_manifest_rejected(self):
        self.payload.write_text("# changed bytes\n", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "PAYLOAD_HASH_MISMATCH"):
            self.verify()
        self.payload.write_text("# Receiver-check card\n", encoding="utf-8")
        envelope = json.loads(self.manifest_path.read_text(encoding="utf-8"))
        envelope["version"] = "9.9.9"
        self.manifest_path.write_text(json.dumps(envelope), encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "SIGNATURE_VERIFICATION_FAILED"):
            self.verify()

    def test_wrong_trust_fingerprint_rejected(self):
        envelope = json.loads(self.manifest_path.read_text(encoding="utf-8"))
        envelope["signature"]["keyId"] = "sha256:" + "0" * 64
        self.manifest_path.write_text(json.dumps(envelope), encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "PUBLIC_KEY_FINGERPRINT"):
            self.verify(expected_key_sha256="0" * 64)

    def test_stale_sequence_and_invalid_rollback_rejected(self):
        with self.assertRaisesRegex(ValueError, "RELEASE_SEQUENCE"):
            self.verify(current_sequence=1)
        self.manifest["rollbackOf"] = "b" * 64
        self.write_signed_manifest()
        with self.assertRaisesRegex(ValueError, "ROLLBACK_TARGET"):
            self.verify()

    def test_signed_rollback_requires_new_sequence_and_prior_payload_hash(self):
        old_digest = self.manifest["payloadSha256"]
        self.manifest["releaseSequence"] = 2
        self.manifest["rollbackOf"] = old_digest
        self.write_signed_manifest()
        result = self.verify(current_sequence=1)
        self.assertTrue(result["rollback"])
        self.assertEqual(result["payloadSha256"], old_digest)

    def test_duplicate_json_keys_rejected(self):
        self.manifest_path.write_text('{"schema":"one","schema":"two"}', encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "DUPLICATE_JSON_KEY"):
            self.verify()

    def test_oversized_manifest_and_payload_rejected(self):
        self.manifest_path.write_bytes(b" " * (MAX_MANIFEST_BYTES + 1))
        with self.assertRaisesRegex(ValueError, "MANIFEST_SIZE"):
            self.verify()
        self.write_signed_manifest()
        self.payload.write_bytes(b"x" * (MAX_PAYLOAD_BYTES + 1))
        with self.assertRaisesRegex(ValueError, "PAYLOAD_SIZE"):
            self.verify()


if __name__ == "__main__":
    unittest.main()
