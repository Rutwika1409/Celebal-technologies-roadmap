"""Pull, clean, and store news articles from the World News REST API."""

from __future__ import annotations

import argparse
import os
from pathlib import Path
from typing import Any

import pandas as pd
import requests
from dotenv import load_dotenv

API_URL = "https://api.worldnewsapi.com/search-news"

SCHEMA = {
    "id": "Int64",
    "title": "string",
    "summary": "string",
    "text": "string",
    "url": "string",
    "image": "string",
    "video": "string",
    "publish_date": "datetime64[ns, UTC]",
    "authors": "string",
    "category": "string",
    "language": "string",
    "source_country": "string",
    "sentiment": "float64",
    "text_word_count": "Int64",
    "fetched_at_utc": "datetime64[ns, UTC]",
}


def load_config(args: argparse.Namespace) -> tuple[str, dict[str, Any]]:
    """Load API credentials and query filters from .env with optional CLI overrides."""
    load_dotenv()

    api_key = (os.getenv("WORLD_NEWS_API_KEY") or "").strip()
    if not api_key:
        raise ValueError("WORLD_NEWS_API_KEY is required in .env or environment variables.")

    raw_number = args.number if args.number is not None else os.getenv("NEWS_NUMBER", "10")
    try:
        number = int(raw_number)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"NEWS_NUMBER must be an integer, got {raw_number!r}.") from exc
    if not 1 <= number <= 100:
        raise ValueError(f"NEWS_NUMBER must be between 1 and 100, got {number}.")

    filters = {
        "language": args.language if args.language is not None else os.getenv("NEWS_LANGUAGE"),
        "text": args.text if args.text is not None else os.getenv("NEWS_TEXT"),
        "categories": args.category if args.category is not None else os.getenv("NEWS_CATEGORY"),
    }
    params: dict[str, Any] = {"number": number}
    params.update({k: v.strip() for k, v in filters.items() if v and v.strip()})

    if len(params) == 1:
        raise ValueError("Provide at least one filter (NEWS_LANGUAGE, NEWS_TEXT, or NEWS_CATEGORY).")
    return api_key, params


def fetch_news(api_key: str, params: dict[str, Any], timeout: int = 20) -> list[dict[str, Any]]:
    """Fetch news articles from the World News API."""
    response = requests.get(API_URL, headers={"x-api-key": api_key}, params=params, timeout=timeout)
    if not response.ok:
        raise RuntimeError(f"API request failed ({response.status_code}): {response.text}")

    payload = response.json()
    if not isinstance(payload, dict) or not isinstance(payload.get("news"), list):
        raise ValueError("Unexpected API response format: missing 'news' list.")
    return payload["news"]


def _clean_text(value: Any, lower: bool = False) -> str | pd._libs.missing.NAType:
    if value is None or (isinstance(value, float) and pd.isna(value)):
        return pd.NA
    cleaned = " ".join(str(value).split())
    if not cleaned:
        return pd.NA
    return cleaned.lower() if lower else cleaned


def _merge_authors(row: pd.Series) -> str | pd._libs.missing.NAType:
    raw = row.get("authors")
    names = [a.strip() for a in raw if isinstance(a, str) and a.strip()] if isinstance(raw, list) else []
    fallback = _clean_text(row.get("author"))
    if not names and not pd.isna(fallback):
        names = [str(fallback)]
    return ", ".join(dict.fromkeys(names)) if names else pd.NA


def _apply_schema(df: pd.DataFrame) -> pd.DataFrame:
    for col, dtype in SCHEMA.items():
        if col not in df.columns:
            df[col] = pd.NA
        if dtype == "Int64" or dtype == "float64":
            df[col] = pd.to_numeric(df[col], errors="coerce").astype(dtype)
        elif dtype == "datetime64[ns, UTC]":
            df[col] = pd.to_datetime(df[col], format="mixed", errors="coerce", utc=True)
        else:
            df[col] = df[col].astype(dtype)
    return df[list(SCHEMA)]


def clean_news(articles: list[dict[str, Any]]) -> pd.DataFrame:
    """Normalize, type-cast, and deduplicate raw World News API records."""
    if not articles:
        return _apply_schema(pd.DataFrame())

    df = pd.DataFrame(articles)
    df["authors"] = df.apply(_merge_authors, axis=1)

    for col in ("title", "summary", "text", "url", "image", "video"):
        if col in df.columns:
            df[col] = df[col].map(_clean_text)

    for col in ("category", "language", "source_country"):
        if col in df.columns:
            df[col] = df[col].map(lambda v: _clean_text(v, lower=True))

    df["fetched_at_utc"] = pd.Timestamp.now("UTC")
    df["text_word_count"] = df["text"].map(lambda v: len(str(v).split()) if not pd.isna(v) else 0)
    df = _apply_schema(df).dropna(subset=["id", "title"]).drop_duplicates(subset=["id"])

    if df["url"].notna().any():
        has_url = df["url"].notna()
        df = pd.concat(
            [df[has_url].drop_duplicates(subset=["url"]), df[~has_url]],
            ignore_index=True,
        )

    return df.sort_values(by=["publish_date", "id"], ascending=[False, True], na_position="last").reset_index(drop=True)


def save_news(df: pd.DataFrame, output_dir: Path, filename: str, fmt: str) -> list[Path]:
    """Save cleaned DataFrame to CSV and/or Parquet."""
    output_dir.mkdir(parents=True, exist_ok=True)
    written: list[Path] = []

    if fmt in ("csv", "both"):
        csv_path = output_dir / f"{filename}.csv"
        df.to_csv(csv_path, index=False, encoding="utf-8-sig")
        written.append(csv_path)

    if fmt in ("parquet", "both"):
        parquet_path = output_dir / f"{filename}.parquet"
        df.to_parquet(parquet_path, engine="pyarrow", index=False)
        written.append(parquet_path)

    return written


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Fetch, clean, and store World News API articles.")
    parser.add_argument("--language", help="2-letter ISO language code (overrides NEWS_LANGUAGE).")
    parser.add_argument("--number", type=int, help="Number of articles 1-100 (overrides NEWS_NUMBER).")
    parser.add_argument("--text", help="Search keywords (overrides NEWS_TEXT).")
    parser.add_argument("--category", help="News category filter (overrides NEWS_CATEGORY).")
    parser.add_argument("--output-dir", type=Path, default=Path("output"))
    parser.add_argument("--filename", default="world_news")
    parser.add_argument("--format", choices=("csv", "parquet", "both"), default="both")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    api_key, params = load_config(args)
    articles = fetch_news(api_key, params)
    df = clean_news(articles)
    paths = save_news(df, args.output_dir, args.filename, args.format)
    print(f"Saved {len(df)} articles -> {', '.join(str(p) for p in paths)}")


if __name__ == "__main__":
    main()
