#!/usr/bin/env python3
import argparse
import ssl
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime


def check_application(url: str, timeout: int = 5, insecure: bool = False):
    context = ssl._create_unverified_context() if insecure else None
    req = urllib.request.Request(url, method="GET", headers={"User-Agent": "AppHealthChecker/1.0"})

    start = time.perf_counter()
    try:
        with urllib.request.urlopen(req, timeout=timeout, context=context) as response:
            elapsed_ms = (time.perf_counter() - start) * 1000
            status_code = response.getcode()
            if 200 <= status_code < 400:
                return "UP", status_code, elapsed_ms, "Healthy response"
            return "DOWN", status_code, elapsed_ms, f"Unexpected status code: {status_code}"
    except urllib.error.HTTPError as e:
        elapsed_ms = (time.perf_counter() - start) * 1000
        return "DOWN", e.code, elapsed_ms, f"HTTP error: {e.reason}"
    except urllib.error.URLError as e:
        elapsed_ms = (time.perf_counter() - start) * 1000
        return "DOWN", None, elapsed_ms, f"Connection failed: {e.reason}"
    except Exception as e:
        elapsed_ms = (time.perf_counter() - start) * 1000
        return "DOWN", None, elapsed_ms, f"Error: {e}"


def main():
    parser = argparse.ArgumentParser(description="Check HTTP/HTTPS application health.")
    parser.add_argument("url", help="Target application URL (e.g., https://wisecow.local)")
    parser.add_argument("--timeout", type=int, default=5, help="Request timeout in seconds")
    parser.add_argument("--insecure", action="store_true", help="Ignore self-signed TLS certificates")
    args = parser.parse_args()

    state, code, latency, message = check_application(args.url, args.timeout, args.insecure)
    ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    code_str = str(code) if code is not None else "N/A"

    print(f"[{ts}] URL: {args.url} | STATUS: {state} | HTTP: {code_str} | LATENCY: {latency:.1f}ms | {message}")
    sys.exit(0 if state == "UP" else 1)


if __name__ == "__main__":
    main()
