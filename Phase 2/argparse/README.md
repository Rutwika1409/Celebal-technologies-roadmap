# argparse Notes

## 1. What is argparse and Why Use It?

Normally, scripts hardcode file paths and options inside the code. With argparse, I can pass input paths, output paths, and flags from the terminal without editing the script.

Benefits:
- Built into Python (no pip install needed).
- Automatically generates --help (-h) documentation.
- Converts string inputs into Python types (like int, float, Path).
- Checks allowed choices and prints clean error messages when arguments are wrong.

Why not sys.argv: sys.argv is just a raw list of strings, breaks if argument order changes, and has no built-in help or validation.

## 2. The 3-Step Pattern

Every argparse script does three things:

```python
import argparse

# 1. Create parser
parser = argparse.ArgumentParser(description="Filter a CSV file.")

# 2. Add arguments
parser.add_argument("--input", required=True, help="Input CSV file path")
parser.add_argument("--output", required=True, help="Output CSV file path")

# 3. Parse arguments
args = parser.parse_args()

print(args.input, args.output)
```

Run in terminal:
```bash
python script.py --input data/raw.csv --output data/clean.csv
```

## 3. Positional vs Optional Arguments

1. Positional arguments:
   - Syntax: parser.add_argument("input_file")
   - Usage: python script.py data.csv
   - Required by default, and order matters.

2. Optional (flag) arguments:
   - Syntax: parser.add_argument("-i", "--input")
   - Usage: python script.py --input data.csv or python script.py -i data.csv
   - Optional by default (value is None unless default= or required=True is set), and order does not matter.

Naming rule: Dashes in flag names become underscores on args. For example, --output-dir becomes args.output_dir.

## 4. Common add_argument() Parameters

- type= : Converts the argument string to a Python type (type=int, type=float, type=Path).
- default= : Value used when the flag is not passed.
- required=True : Forces an optional flag to be provided.
- choices= : Restricts values to a fixed list (choices=["csv", "parquet"]).
- help= : Description shown in --help.
- metavar= : Placeholder name shown in --help (e.g. metavar="FILE").
- dest= : Custom attribute name on args instead of the flag name.

### Special Actions (action=)

- action="store_true" : Flag acts as a boolean switch (True if passed, False if omitted).
- action="store_false" : Opposite switch (False if passed, True if omitted).
- action="append" : Lets a flag be passed multiple times into a list (--col id --col title gives ["id", "title"]).
- action="count" : Counts how many times a flag is repeated (-vv gives 2).
- action="version" : Prints version and exits (parser.add_argument("--version", action="version", version="1.0")).

### Multiple Values (nargs=)

- nargs="?" : 0 or 1 value.
- nargs="*" : 0 or more values (returns a list).
- nargs="+" : 1 or more values (returns a list, errors if empty).
- nargs=2 : Exact number of values (returns a list of 2 items).

## 5. Handling Input and Output Paths

Using pathlib.Path with type=Path is cleaner than plain strings:

```python
import argparse
from pathlib import Path

parser = argparse.ArgumentParser(description="Process a CSV file.")
parser.add_argument("-i", "--input", type=Path, required=True, help="Input file path")
parser.add_argument("-o", "--output", type=Path, required=True, help="Output file path")
args = parser.parse_args()

if not args.input.is_file():
    parser.error(f"Input file not found: {args.input}")

args.output.parent.mkdir(parents=True, exist_ok=True)
```

Using parser.error(...) prints the usage message and exits cleanly instead of showing a full traceback.

## 6. Grouping, Mutual Exclusion, and Subcommands

1. Mutually exclusive group (flags that cannot be used together):

```python
group = parser.add_mutually_exclusive_group()
group.add_argument("-v", "--verbose", action="store_true", help="Detailed output")
group.add_argument("-q", "--quiet", action="store_true", help="Suppress output")
```

2. Argument groups (organizes --help into sections):

```python
io_group = parser.add_argument_group("Input / Output")
io_group.add_argument("-i", "--input", type=Path, required=True)
io_group.add_argument("-o", "--output", type=Path, required=True)
```

3. Subcommands (like git status or git commit):

```python
subparsers = parser.add_subparsers(dest="command", required=True)

inspect_p = subparsers.add_parser("inspect", help="Inspect a file")
inspect_p.add_argument("--input", type=Path, required=True)

filter_p = subparsers.add_parser("filter", help="Filter and save a file")
filter_p.add_argument("--input", type=Path, required=True)
filter_p.add_argument("--output", type=Path, required=True)
```

## 7. Help Formatting, Custom Validation, and Notebooks

- Show default values in --help automatically:
  Use formatter_class=argparse.ArgumentDefaultsHelpFormatter in ArgumentParser(...).

- Custom type validator function:
  Write a function that raises argparse.ArgumentTypeError("...") on bad input and pass it to type=.

- Ignore extra unknown arguments:
  args, unknown = parser.parse_known_args()

- Running argparse in Jupyter notebooks (.ipynb):
  Jupyter passes its own kernel flags in sys.argv, so calling parser.parse_args() with no arguments will fail. Pass a list of arguments directly instead:
  args = parser.parse_args(["--input", "in.csv", "--output", "out.csv"])

## 8. Common Mistakes to Avoid

1. Never use type=bool. In Python, bool("False") is True because it is a non-empty string. Always use action="store_true" or action="store_false".
2. Do not put required=True on positional arguments (they are already required).
3. Remember dashes become underscores on args (--min-words -> args.min_words).
4. In .py scripts, keep CLI parsing inside main() under if __name__ == "__main__": so functions can still be imported without triggering argparse.
