from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from app.config import get_settings  # noqa: E402
from app.graph_builder import GraphBuilder  # noqa: E402


def main() -> None:
    builder = GraphBuilder(settings=get_settings())
    try:
        builder.create_constraints()
        builder.load_clinical_rules(get_settings().data_dir / "clinical_rules.csv")
        result = builder.seed_demo_graph()
        print(f"Seeded demo graph: {result}")
    finally:
        builder.close()


if __name__ == "__main__":
    main()

