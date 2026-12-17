from __future__ import annotations

import time
import requests


def wait_for_politeness(host: str, host_last_fetch: dict[str, float], delay: float) -> None:
    last = host_last_fetch.get(host)
    if last is None:
        return
    elapsed = time.monotonic() - last
    if elapsed < delay:
        time.sleep(delay - elapsed)


def fetch_url(session: requests.Session, url: str, timeout: int, max_retries: int, host: str, host_last_fetch: dict[str, float]):
    response = None
    fetch_error = None
    for attempt in range(max_retries + 1):
        try:
            response = session.get(url, timeout=timeout, allow_redirects=True)
            host_last_fetch[host] = time.monotonic()
            return response, None
        except requests.RequestException as exc:
            fetch_error = type(exc).__name__
            host_last_fetch[host] = time.monotonic()
            if attempt < max_retries:
                time.sleep(0.5 * (attempt + 1))
            else:
                return None, fetch_error
    return response, fetch_error
