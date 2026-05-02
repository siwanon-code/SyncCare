from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from app.evaluator import Evaluator  # noqa: E402


def main() -> None:
    result = Evaluator().run()
    print("Evaluation metrics:")
    for row in result["metrics"]:
        print(row)
    print(f"JSON: {result['json_path']}")
    print(f"CSV: {result['csv_path']}")


if __name__ == "__main__":
    main()

