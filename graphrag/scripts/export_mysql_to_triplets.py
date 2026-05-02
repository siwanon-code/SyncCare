from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from app.config import get_settings  # noqa: E402
from app.graph_builder import GraphBuilder  # noqa: E402


def main() -> None:
    settings = get_settings()
    builder = GraphBuilder(settings=settings)
    try:
        result = builder.export_mysql_triplets(settings.data_dir / "generated_patient_triplets.csv")
        print(f"Exported {result['triplets']} triplets to {result['path']}")
    finally:
        builder.close()


if __name__ == "__main__":
    main()

