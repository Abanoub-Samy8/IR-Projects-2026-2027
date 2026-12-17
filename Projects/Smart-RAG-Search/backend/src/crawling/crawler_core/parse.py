from __future__ import annotations

import re
from bs4 import BeautifulSoup
from src.crawling.urlnorm import normalize


def extract_title(soup: BeautifulSoup) -> str:
    if soup.title and soup.title.get_text(strip=True):
        return soup.title.get_text(" ", strip=True)
    h1 = soup.find("h1")
    if h1:
        return h1.get_text(" ", strip=True)
    return "Untitled"


def clean_main_content(soup: BeautifulSoup) -> tuple[str, str]:
    """Return (title, markdown_body) with obvious boilerplate removed."""
    for tag in soup.find_all(["script", "style", "noscript", "svg", "form", "iframe"]):
        tag.decompose()
    for tag in soup.find_all(["nav", "footer", "header", "aside"]):
        tag.decompose()
    for tag in soup.find_all(attrs={"role": ["navigation", "banner", "contentinfo", "complementary"]}):
        tag.decompose()

    title = extract_title(soup)
    root = soup.find("main") or soup.find("article") or soup.body or soup
    lines: list[str] = [f"# {title}", ""]

    for element in root.find_all(["h1", "h2", "h3", "h4", "p", "li", "pre"]):
        text = element.get_text(" ", strip=True)
        if not text:
            continue
        if element.name == "h1":
            if text == title:
                continue
            lines.append(f"# {text}")
        elif element.name == "h2":
            lines.append(f"## {text}")
        elif element.name == "h3":
            lines.append(f"### {text}")
        elif element.name == "h4":
            lines.append(f"#### {text}")
        elif element.name == "li":
            lines.append(f"- {text}")
        elif element.name == "pre":
            lines.append("```")
            lines.append(element.get_text("\n", strip=False).rstrip())
            lines.append("```")
        else:
            lines.append(text)
        lines.append("")

    if len(lines) <= 2:
        fallback = root.get_text("\n", strip=True)
        if fallback:
            lines.extend([fallback, ""])

    body = "\n".join(lines).strip() + "\n"
    return title, body


def extract_links(soup: BeautifulSoup, page_url: str) -> list[str]:
    links: list[str] = []
    for tag in soup.find_all("a", href=True):
        href = tag.get("href")
        if not href:
            continue
        normalized = normalize(href, base=page_url)
        if normalized:
            links.append(normalized)
    return links
