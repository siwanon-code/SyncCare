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
        builder.create_constraints()
        result = builder.load_triplets(settings.data_dir / "clinical_triplets.csv")
        print(f"Loaded {result['nodes']} nodes and {result['relationships']} relationships")
    finally:
        builder.close()


if __name__ == "__main__":
    main()

