"""Convert a CSV file to Parquet with pandas/pyarrow and compare file size and read speed."""

from __future__ import annotations

import argparse
import time
from pathlib import Path
from typing import Callable

import pandas as pd

DEFAULT_CSV = Path("output/world_news.csv")
DEFAULT_PARQUET = Path("output/world_news_from_csv.parquet")


def convert_csv_to_parquet(
    csv_path: Path, parquet_path: Path, compression: str | None = "snappy"
) -> pd.DataFrame:
    """Read CSV with pandas and write Parquet with pyarrow."""
    if not csv_path.exists():
        raise FileNotFoundError(f"CSV file not found: {csv_path}")

    header = pd.read_csv(csv_path, nrows=0).columns
    date_cols = [col for col in ("publish_date", "fetched_at_utc") if col in header]

    df = pd.read_csv(csv_path, parse_dates=date_cols)
    parquet_path.parent.mkdir(parents=True, exist_ok=True)
    df.to_parquet(parquet_path, engine="pyarrow", compression=compression, index=False)
    return df


def benchmark_read(reader: Callable[[], pd.DataFrame], runs: int) -> tuple[float, float]:
    """Return (avg_ms, min_ms) across N runs after one warmup read."""
    reader()
    timings_ms: list[float] = []
    for _ in range(runs):
        start = time.perf_counter()
        reader()
        timings_ms.append((time.perf_counter() - start) * 1000)
    return sum(timings_ms) / len(timings_ms), min(timings_ms)


def print_comparison(csv_path: Path, parquet_path: Path, runs: int, rows: int, cols: int) -> None:
    """Print file size and read speed comparison between CSV and Parquet."""
    csv_bytes = csv_path.stat().st_size
    pq_bytes = parquet_path.stat().st_size
    size_diff_pct = ((pq_bytes - csv_bytes) / csv_bytes) * 100 if csv_bytes else 0.0

    csv_avg, csv_min = benchmark_read(lambda: pd.read_csv(csv_path), runs)
    pq_avg, pq_min = benchmark_read(lambda: pd.read_parquet(parquet_path, engine="pyarrow"), runs)
    speedup = csv_avg / pq_avg if pq_avg else 0.0

    print(f"Dataset: {rows} rows x {cols} columns ({runs} timed reads)")
    print(f"CSV size:     {csv_bytes:,} bytes ({csv_bytes / 1024:.2f} KB)")
    print(f"Parquet size: {pq_bytes:,} bytes ({pq_bytes / 1024:.2f} KB) [{size_diff_pct:+.1f}% vs CSV]")
    print(f"CSV read:     avg {csv_avg:.3f} ms | min {csv_min:.3f} ms")
    print(f"Parquet read: avg {pq_avg:.3f} ms | min {pq_min:.3f} ms ({speedup:.2f}x vs CSV)")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Convert CSV to Parquet and compare size + read speed.")
    parser.add_argument("--csv", type=Path, default=DEFAULT_CSV)
    parser.add_argument("--parquet", type=Path, default=DEFAULT_PARQUET)
    parser.add_argument("--compression", default="snappy", choices=("snappy", "gzip", "zstd", "none"))
    parser.add_argument("--runs", type=int, default=20, help="Number of timed read iterations (default: 20).")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    compression = None if args.compression == "none" else args.compression
    df = convert_csv_to_parquet(args.csv, args.parquet, compression=compression)
    print_comparison(args.csv, args.parquet, args.runs, len(df), len(df.columns))


if __name__ == "__main__":
    main()
