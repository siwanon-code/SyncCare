from __future__ import annotations

from contextlib import suppress
from typing import Any

from neo4j import GraphDatabase

from .config import Settings, get_settings


class Neo4jClient:
    def __init__(self, settings: Settings | None = None) -> None:
        self.settings = settings or get_settings()
        self._driver = GraphDatabase.driver(
            self.settings.neo4j_uri,
            auth=(self.settings.neo4j_user, self.settings.neo4j_password),
        )

    def close(self) -> None:
        with suppress(Exception):
            self._driver.close()

    def health(self) -> dict[str, Any]:
        try:
            self.query("RETURN 1 AS ok")
            return {"connected": True, "uri": self.settings.neo4j_uri}
        except Exception as exc:  # pragma: no cover - depends on external service
            return {"connected": False, "uri": self.settings.neo4j_uri, "error": str(exc)}

    def query(self, cypher: str, parameters: dict[str, Any] | None = None) -> list[dict[str, Any]]:
        parameters = parameters or {}
        with self._driver.session() as session:
            result = session.run(cypher, parameters)
            return [dict(record) for record in result]

