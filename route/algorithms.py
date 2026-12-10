"""Breadth-first, uniform-cost, and A* search for weighted route graphs."""

from __future__ import annotations

import heapq
from collections import deque
from itertools import count
from typing import Callable


def route_cost(graph: dict[str, dict[str, float]], route: list[str]) -> float:
    return sum(graph[left][right] for left, right in zip(route, route[1:]))


def bfs(graph: dict[str, dict[str, float]], start: str, goal: str) -> dict:
    """Find a route with fewest edges; it does not minimize weighted distance."""
    queue = deque([start])
    parent: dict[str, str | None] = {start: None}
    explored = 0
    while queue:
        current = queue.popleft()
        explored += 1
        if current == goal:
            break
        for neighbor in graph[current]:
            if neighbor not in parent:
                parent[neighbor] = current
                queue.append(neighbor)
    return _result(graph, parent, start, goal, explored)


def _best_first(
    graph: dict[str, dict[str, float]],
    start: str,
    goal: str,
    heuristic: Callable[[str], float],
) -> dict:
    sequence = count()
    frontier = [(heuristic(start), 0.0, next(sequence), start)]
    best_cost = {start: 0.0}
    parent: dict[str, str | None] = {start: None}
    explored = 0
    while frontier:
        _, cost, _, current = heapq.heappop(frontier)
        if cost > best_cost.get(current, float("inf")):
            continue
        explored += 1
        if current == goal:
            break
        for neighbor, weight in graph[current].items():
            new_cost = cost + weight
            if new_cost < best_cost.get(neighbor, float("inf")):
                best_cost[neighbor] = new_cost
                parent[neighbor] = current
                priority = new_cost + heuristic(neighbor)
                heapq.heappush(
                    frontier, (priority, new_cost, next(sequence), neighbor)
                )
    return _result(graph, parent, start, goal, explored)


def ucs(graph: dict[str, dict[str, float]], start: str, goal: str) -> dict:
    return _best_first(graph, start, goal, lambda _node: 0.0)


def astar(
    graph: dict[str, dict[str, float]],
    start: str,
    goal: str,
    heuristic: Callable[[str], float],
) -> dict:
    return _best_first(graph, start, goal, heuristic)


def _result(
    graph: dict[str, dict[str, float]],
    parent: dict[str, str | None],
    start: str,
    goal: str,
    explored: int,
) -> dict:
    if goal not in parent:
        return {"route": None, "total_distance_km": None, "explored_nodes": explored}
    route = []
    current: str | None = goal
    while current is not None:
        route.append(current)
        current = parent[current]
    route.reverse()
    return {
        "route": route,
        "total_distance_km": round(route_cost(graph, route), 2),
        "explored_nodes": explored,
    }
