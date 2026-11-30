#!/usr/bin/env python3
"""Read-only LuHm external HTTPS chain, issuer, and expiry probe.

Uses the operating system trusted CA store, HTTPS SNI, and hostname checking.
Fails for invalid, expired, self-signed or too-short-lived certificates, and
for an issuer that violates the per-host issuer policy below. Only public
certificate metadata is written to stdout.

PATCH (2026-11-25, staged for Crown — not yet in repo):
Reachability failures (DNS failure, connect timeout, connection refused,
host/network unreachable) are reported with the distinct status UNREACHABLE
and do NOT fail the run: a host whose origin is intentionally not deployed
yet is a known infrastructure state, not a certificate trust failure.
Certificate trust failures on a reachable host (invalid chain, hostname
mismatch, expired, self-signed, non-Let's-Encrypt issuer, validity below
threshold) still report RED and fail the run. UNREACHABLE is never GREEN.

PATCH (2026-11-30, Professor GREEN — merge/reconcile/deploy order):
Per-host issuer policy. Let's Encrypt is the canonical CA and remains
REQUIRED for every host whose certificate the Professor controls (his own
Cloudflare zone). Verified 2026-11-30 (SSL Labs assessment + certificate
transparency records): Render provisions ALL of its certificates from
Google Trust Services — both the shared *.onrender.com wildcard and the
dedicated mcp.eggiebagelface.art custom-domain certificates (issued
2026-11-22, valid to 2027-02-20). A platform host can never present a
Let's Encrypt certificate, so the daily watch failed RED on the Render
host every run regardless of certificate health. Platform hosts are now
held to full chain, hostname and expiry validation with their platform
CA pinned and the issuer recorded in the receipt. Any host not listed in
PLATFORM_ISSUER_HOSTS defaults to the strict Let's Encrypt requirement,
so a future host silently served by the wrong CA still reports RED.
"""
from __future__ import annotations
import argparse
import datetime as dt
import errno
import hashlib
import json
import socket
import ssl
import sys

REACHABILITY_ERRNOS = {
    errno.ETIMEDOUT,
    errno.ECONNREFUSED,
    errno.EHOSTUNREACH,
    errno.ENETUNREACH,
    errno.EHOSTDOWN,
}

# Per-host issuer policy (2026-11-30): hosts whose certificates are
# provisioned by a platform CA the Professor does not control, mapped to
# the issuer fragment their certificates must carry. Every other host
# must present a Let's Encrypt certificate (the canonical CA).
PLATFORM_ISSUER_HOSTS = {
    "luhm-os-harness-green.onrender.com": "google trust services",
    "mcp.eggiebagelface.art": "google trust services",
}


def is_reachability_error(exc: BaseException) -> bool:
    """True when the failure happened before any TLS trust decision."""
    if isinstance(exc, ssl.SSLError):
        return False  # a TLS-layer failure is a trust failure, conservatively
    if isinstance(exc, (socket.gaierror, ConnectionRefusedError,
                        TimeoutError, socket.timeout)):
        return True
    if isinstance(exc, OSError) and exc.errno in REACHABILITY_ERRNOS:
        return True
    return False


def check_issuer(host: str, issuer: str) -> bool:
    """Enforce the per-host issuer policy. Returns True when the issuer is
    the canonical Let's Encrypt CA; raises ValueError on any violation."""
    lowered = issuer.lower()
    platform_ca = PLATFORM_ISSUER_HOSTS.get(host)
    if platform_ca is not None:
        if platform_ca not in lowered:
            raise ValueError(
                "certificate issuer is not the platform CA ("
                + platform_ca + "): " + issuer)
        return False
    if "let's encrypt" not in lowered and "lets encrypt" not in lowered:
        raise ValueError("certificate issuer is not Let's Encrypt: " + issuer)
    return True


def probe(host: str, min_valid_days: int, timeout: float) -> dict:
    context = ssl.create_default_context()
    context.check_hostname = True
    context.verify_mode = ssl.CERT_REQUIRED
    with socket.create_connection((host, 443), timeout=timeout) as raw:
        with context.wrap_socket(raw, server_hostname=host) as sock:
            decoded = sock.getpeercert()
            der = sock.getpeercert(binary_form=True)
            if not decoded or not der:
                raise ValueError("missing trusted server certificate")
            issuer_parts = [
                str(key) + "=" + str(value)
                for rdn in decoded.get("issuer", ())
                for key, value in rdn
            ]
            issuer = ", ".join(issuer_parts)
            not_after = dt.datetime.fromtimestamp(
                ssl.cert_time_to_seconds(decoded["notAfter"]), dt.timezone.utc
            )
            not_before = dt.datetime.fromtimestamp(
                ssl.cert_time_to_seconds(decoded["notBefore"]), dt.timezone.utc
            )
            now = dt.datetime.now(dt.timezone.utc)
            remaining_days = (not_after - now).total_seconds() / 86400
            lets_encrypt = check_issuer(host, issuer)
            if remaining_days < min_valid_days:
                raise ValueError("certificate expires inside threshold")
            return {
                "hostname": host,
                "trustedChain": True,
                "hostnameMatches": True,
                "issuer": issuer,
                "issuerPolicy": (
                    "PLATFORM_CA" if host in PLATFORM_ISSUER_HOSTS
                    else "CANONICAL_CA"
                ),
                "san": [
                    value for kind, value in decoded.get("subjectAltName", ())
                    if kind == "DNS"
                ],
                "notBeforeUtc": not_before.isoformat(),
                "notAfterUtc": not_after.isoformat(),
                "remainingDays": round(remaining_days, 1),
                "leafSha256": hashlib.sha256(der).hexdigest(),
                "tlsVersion": sock.version(),
                "letsEncrypt": lets_encrypt,
                "status": "GREEN",
            }


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--host", action="append", required=True,
                   help="DNS hostname to probe (repeat for each active public endpoint)")
    p.add_argument("--min-valid-days", type=int, default=14)
    p.add_argument("--timeout", type=float, default=10)
    p.add_argument("--json", action="store_true", help="Output JSON receipts")
    opts = p.parse_args()
    if opts.min_valid_days < 0 or opts.timeout <= 0:
        p.error("min-valid-days must be nonnegative; timeout positive")
    results = []
    failed = False
    unreachable = False
    for host in dict.fromkeys(opts.host):
        try:
            value = probe(host, opts.min_valid_days, opts.timeout)
        except (OSError, ssl.SSLError, ValueError, KeyError) as exc:
            if not isinstance(exc, ValueError) and is_reachability_error(exc):
                value = {"hostname": host, "status": "UNREACHABLE",
                         "error": str(exc)}
                unreachable = True
            else:
                value = {"hostname": host, "status": "RED", "error": str(exc)}
                failed = True
        results.append(value)
    if opts.json:
        print(json.dumps({"schema": "luhmOs.publicTlsTrustReceipt.v1",
                          "results": results,
                          "allGreen": not failed and not unreachable,
                          "anyUnreachable": unreachable}, indent=2))
    else:
        for item in results:
            print(item["hostname"], item["status"],
                  item.get("issuer", item.get("error", "")))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
