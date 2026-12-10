"""Compare BFS, UCS, and A* over the same weighted facility-location graph."""

from __future__ import annotations

from time import perf_counter

from algorithms import astar, bfs, ucs
from graph import haversine_km, point


def compare(
    graph: dict[str, dict[str, float]],
    locations: dict[str, dict],
    start: str,
    goal: str,
) -> list[dict]:
    heuristic = lambda node: haversine_km(point(locations[node]), point(locations[goal]))
    rows = []
    for name, search in (
        ("bfs", lambda: bfs(graph, start, goal)),
        ("ucs", lambda: ucs(graph, start, goal)),
        ("astar", lambda: astar(graph, start, goal, heuristic)),
    ):
        began = perf_counter()
        result = search()
        result["execution_time_ms"] = round((perf_counter() - began) * 1000, 5)
        result["algorithm"] = name
        rows.append(result)
    return rows
