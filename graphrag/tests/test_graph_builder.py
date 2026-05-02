import csv

from app.graph_builder import GraphBuilder, safe_relationship


class FakeNeo4j:
    def __init__(self):
        self.calls = []

    def query(self, cypher, parameters=None):
        self.calls.append((cypher, parameters or {}))
        return []

    def close(self):
        pass


def test_safe_relationship_sanitizes_values():
    assert safe_relationship("triggers alert") == "TRIGGERS"
    assert safe_relationship("123bad") == "RELATED_TO"


def test_load_triplets_uses_merge(tmp_path):
    path = tmp_path / "triplets.csv"
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=["subject", "predicate", "object", "source"])
        writer.writeheader()
        writer.writerow({
            "subject": "SpO2Low",
            "predicate": "TRIGGERS_ALERT",
            "object": "HypoxemiaAlert",
            "source": "unit",
        })
    fake = FakeNeo4j()
    builder = GraphBuilder(neo4j_client=fake)
    result = builder.load_triplets(path)
    assert result["relationships"] == 1
    assert any("MERGE" in call[0] for call in fake.calls)
