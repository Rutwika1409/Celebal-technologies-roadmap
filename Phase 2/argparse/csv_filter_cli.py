"""Proper CLI tool using argparse to filter a CSV dataset with input/output path arguments."""

from __future__ import annotations

import argparse
from pathlib import Path
from typing import Sequence

import pandas as pd


def positive_or_zero_int(value: str) -> int:
    """Validate that a CLI integer argument is >= 0."""
    try:
        parsed = int(value)
    except ValueError as exc:
        raise argparse.ArgumentTypeError(f"Expected an integer, got {value!r}") from exc
    if parsed < 0:
        raise argparse.ArgumentTypeError(f"Expected >= 0, got {parsed}")
    return parsed


def build_parser() -> argparse.ArgumentParser:
    """Build and return the CLI argument parser."""
    parser = argparse.ArgumentParser(
        description="Filter a CSV dataset and write the result to CSV or Parquet.",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )

    io_group = parser.add_argument_group("Input / Output")
    io_group.add_argument(
        "-i", "--input",
        type=Path,
        required=True,
        help="Path to the input CSV file.",
    )
    io_group.add_argument(
        "-o", "--output",
        type=Path,
        required=True,
        help="Path to write the output file (.csv or .parquet).",
    )

    filter_group = parser.add_argument_group("Filtering & Columns")
    filter_group.add_argument(
        "--category",
        help="Filter rows matching this category (case-insensitive).",
    )
    filter_group.add_argument(
        "--min-words",
        type=positive_or_zero_int,
        default=0,
        help="Keep rows where text_word_count >= this value (if column exists).",
    )
    filter_group.add_argument(
        "--columns",
        nargs="+",
        help="Optional list of columns to keep in the output.",
    )

    verbosity = parser.add_mutually_exclusive_group()
    verbosity.add_argument("-v", "--verbose", action="store_true", help="Print detailed summary.")
    verbosity.add_argument("-q", "--quiet", action="store_true", help="Suppress console output.")
    return parser


def filter_and_save(
    input_path: Path,
    output_path: Path,
    category: str | None = None,
    min_words: int = 0,
    columns: list[str] | None = None,
) -> tuple[int, int, Path]:
    """Read input CSV, apply optional filters/column selection, and save to CSV or Parquet."""
    df = pd.read_csv(input_path)
    initial_rows = len(df)

    if category is not None:
        if "category" not in df.columns:
            raise ValueError("Cannot filter by --category: 'category' column not found.")
        df = df[df["category"].astype(str).str.lower() == category.strip().lower()]

    if min_words > 0:
        if "text_word_count" not in df.columns:
            raise ValueError("Cannot filter by --min-words: 'text_word_count' column not found.")
        df = df[pd.to_numeric(df["text_word_count"], errors="coerce").fillna(0) >= min_words]

    if columns:
        missing = [col for col in columns if col not in df.columns]
        if missing:
            raise ValueError(f"Requested columns not found: {missing}")
        df = df[columns]

    output_path.parent.mkdir(parents=True, exist_ok=True)
    suffix = output_path.suffix.lower()
    if suffix == ".parquet":
        df.to_parquet(output_path, engine="pyarrow", index=False)
    else:
        df.to_csv(output_path, index=False, encoding="utf-8-sig")

    return initial_rows, len(df), output_path


def main(argv: Sequence[str] | None = None) -> None:
    parser = build_parser()
    args = parser.parse_args(argv)

    if not args.input.is_file():
        parser.error(f"Input file does not exist: {args.input}")

    try:
        before_rows, after_rows, saved_path = filter_and_save(
            input_path=args.input,
            output_path=args.output,
            category=args.category,
            min_words=args.min_words,
            columns=args.columns,
        )
    except ValueError as exc:
        parser.error(str(exc))

    if not args.quiet:
        print(f"Processed {before_rows} -> {after_rows} rows | Saved to: {saved_path}")
        if args.verbose:
            print(f"Input:  {args.input.resolve()}")
            print(f"Output: {saved_path.resolve()} ({saved_path.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
