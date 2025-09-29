"""Summarize LCOV coverage results.

Usage:

    python tooling/coverage_summary.py --lcov coverage/lcov.info
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
import sys
from pathlib import Path
from typing import Iterable


@dataclass
class FileCoverage:
    path: Path
    lines_found: int
    lines_hit: int

    @property
    def percentage(self) -> float:
        return (self.lines_hit / self.lines_found * 100) if self.lines_found else 0.0


def parse_lcov(lines: Iterable[str]) -> list[FileCoverage]:
    records: list[FileCoverage] = []
    current_path: Path | None = None
    lines_found = 0
    lines_hit = 0

    for raw_line in lines:
        line = raw_line.strip()
        if not line:
            continue

        if line.startswith("SF:"):
            if current_path is not None:
                records.append(FileCoverage(current_path, lines_found, lines_hit))
            current_path = Path(line[3:])
            lines_found = 0
            lines_hit = 0
        elif line.startswith("LF:"):
            lines_found = int(line[3:])
        elif line.startswith("LH:"):
            lines_hit = int(line[3:])
        elif line == "end_of_record":
            if current_path is not None:
                records.append(FileCoverage(current_path, lines_found, lines_hit))
                current_path = None
                lines_found = 0
                lines_hit = 0

    if current_path is not None:
        records.append(FileCoverage(current_path, lines_found, lines_hit))

    return records


def format_percentage(value: float) -> str:
    return f"{value:.2f}%"


def main() -> None:
    parser = argparse.ArgumentParser(description="Summarize LCOV coverage")
    parser.add_argument(
        "--lcov",
        type=Path,
        default=Path("coverage/lcov.info"),
        help="Path to lcov.info file",
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=0,
        help="Limit number of per-file entries shown (0 = all)",
    )
    parser.add_argument(
        "--min",
        type=float,
        default=None,
        help="Fail if overall coverage percent is below this threshold",
    )

    args = parser.parse_args()
    if not args.lcov.exists():
        raise SystemExit(f"LCOV file not found: {args.lcov}")

    records = parse_lcov(args.lcov.read_text(encoding="utf-8").splitlines())

    total_found = sum(record.lines_found for record in records)
    total_hit = sum(record.lines_hit for record in records)
    overall = (total_hit / total_found * 100) if total_found else 0.0

    print(
        "Overall coverage: "
        f"{total_hit} / {total_found} lines "
        f"({format_percentage(overall)})"
    )

    if args.min is not None and overall < args.min:
        print(
            f"Coverage {overall:.2f}% is below required {args.min:.2f}%",
            file=sys.stderr,
        )
        raise SystemExit(1)

    if not records:
        return

    sorted_records = sorted(records, key=lambda record: record.percentage, reverse=True)
    limit = args.limit if args.limit > 0 else len(sorted_records)

    print("\nPer-file coverage:")
    for record in sorted_records[:limit]:
        print(
            f"  {record.path.as_posix():<60} "
            f"{record.lines_hit:4} / {record.lines_found:<4} "
            f"({format_percentage(record.percentage)})"
        )


if __name__ == "__main__":
    main()


