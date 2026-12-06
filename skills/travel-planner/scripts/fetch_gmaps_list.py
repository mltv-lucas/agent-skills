#!/usr/bin/env python3
"""Fetch and parse pinned places from a shared Google Maps list URL.

Usage:
    python3 fetch_gmaps_list.py "https://maps.app.goo.gl/..."
"""

import html as html_lib
import json
import re
import subprocess
import sys

UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) "
    "Chrome/120.0.0.0 Safari/537.36"
)


def resolve_short_url(url: str) -> str:
    """Resolve maps.app.goo.gl / goo.gl redirects using default curl UA."""
    if "goo.gl" not in url:
        return url
    res = subprocess.run(
        ["curl", "-sI", url],
        capture_output=True,
        text=True,
        check=True,
    )
    for line in res.stdout.splitlines():
        if line.lower().startswith("location:"):
            return line.split(":", 1)[1].strip()
    return url


def curl_get(url: str) -> str:
    res = subprocess.run(
        ["curl", "-sL", "-A", UA, url],
        capture_output=True,
        text=True,
        check=True,
    )
    return res.stdout


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: fetch_gmaps_list.py <google_maps_shared_list_url>", file=sys.stderr)
        sys.exit(1)

    url = resolve_short_url(sys.argv[1])
    page_html = curl_get(url)

    m = re.search(r'href="(/maps/preview/entitylist/getlist\?[^"]+)"', page_html)
    if not m:
        print(
            "Error: Could not find entitylist/getlist preload URL. "
            "Make sure the Google Maps list is shared as 'Anyone with the link can view'.",
            file=sys.stderr,
        )
        sys.exit(2)

    getlist_url = "https://www.google.com" + html_lib.unescape(m.group(1))
    raw = curl_get(getlist_url)
    if raw.startswith(")]}'"):
        raw = raw.split("\n", 1)[1]

    data = json.loads(raw)
    root = data[0] if isinstance(data, list) and data else []
    title = root[4] if len(root) > 4 else ""
    items = root[8] if len(root) > 8 and isinstance(root[8], list) else []

    places = []
    for item in items:
        name = item[2] if len(item) > 2 else ""
        note = item[3] if len(item) > 3 else ""
        loc = item[1] if len(item) > 1 and isinstance(item[1], list) else []
        short_addr = loc[2] if len(loc) > 2 else ""
        full_addr = loc[4] if len(loc) > 4 else ""
        coords = loc[5] if len(loc) > 5 and isinstance(loc[5], list) else []
        lat = coords[2] if len(coords) > 2 else None
        lng = coords[3] if len(coords) > 3 else None

        maps_url = (
            f"https://www.google.com/maps/search/?api=1&query={lat},{lng}"
            if lat is not None and lng is not None
            else ""
        )
        places.append(
            {
                "name": name,
                "address": full_addr or short_addr,
                "lat": lat,
                "lng": lng,
                "note": note,
                "maps_url": maps_url,
            }
        )

    print(json.dumps({"list_title": title, "count": len(places), "places": places}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
