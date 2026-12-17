"""robots.txt and Crawl-delay wrapper. Owner: Sara Ahmed.

Study before coding:
  - Section4.ipynb — Section 04: the request loop that fetches a page.
Politeness rules come from Lecture 05 (robots.txt, delay, bandwidth cap).
"""

from __future__ import annotations

from urllib.parse import urlsplit
from urllib.robotparser import RobotFileParser

import requests

from src.utils import config


class RobotsCache:
    """Per-host robots.txt parser cache."""

    def __init__(self, user_agent: str = config.USER_AGENT, timeout: int = config.REQUEST_TIMEOUT):
        self.user_agent = user_agent
        self.timeout = timeout
        self._parsers: dict[str, RobotFileParser | None] = {}

    def _host_key(self, url_or_host: str) -> tuple[str, str, str]:
        parts = urlsplit(url_or_host)
        if parts.scheme and parts.netloc:
            scheme = parts.scheme.lower()
            netloc = parts.netloc.lower()
            host = (parts.hostname or netloc).lower()
        else:
            host = (parts.path or url_or_host).lower().strip("/")
            scheme = "https"
            netloc = host
        return host, scheme, netloc

    def get(self, url_or_host: str) -> RobotFileParser | None:
        host, scheme, netloc = self._host_key(url_or_host)
        if not host:
            return None
        if host in self._parsers:
            return self._parsers[host]

        robots_url = f"{scheme}://{netloc}/robots.txt"
        parser = RobotFileParser()
        parser.set_url(robots_url)
        try:
            response = requests.get(
                robots_url,
                headers={"User-Agent": self.user_agent},
                timeout=self.timeout,
            )
            if response.status_code >= 400:
                # Missing robots means no explicit restrictions.
                parser.parse([])
            else:
                parser.parse(response.text.splitlines())
            self._parsers[host] = parser
        except requests.RequestException:
            # Conservative fallback: if robots cannot be fetched, allow and let request handle errors.
            parser.parse([])
            self._parsers[host] = parser
        return self._parsers[host]

    def can_fetch(self, url: str, user_agent: str = config.USER_AGENT) -> bool:
        parser = self.get(url)
        if parser is None:
            return False
        try:
            return parser.can_fetch(user_agent, url)
        except Exception:
            return False

    def crawl_delay(self, url_or_host: str, user_agent: str = config.USER_AGENT) -> float | None:
        parser = self.get(url_or_host)
        if parser is None:
            return None
        try:
            delay = parser.crawl_delay(user_agent)
        except Exception:
            return None
        if delay is None:
            return None
        try:
            return float(delay)
        except (TypeError, ValueError):
            return None


_DEFAULT_CACHE = RobotsCache()


def can_fetch(url: str, user_agent: str = config.USER_AGENT) -> bool:
    """True when robots.txt permits fetching ``url``."""
    return _DEFAULT_CACHE.can_fetch(url, user_agent=user_agent)


def crawl_delay(host: str, user_agent: str = config.USER_AGENT) -> float | None:
    """Return the host's Crawl-delay in seconds, or None when not stated."""
    return _DEFAULT_CACHE.crawl_delay(host, user_agent=user_agent)
