"""Build an estimated weighted graph over the restaurant and charity points."""

from __future__ import annotations

from itertools import combinations
from math import asin, cos, radians, sin, sqrt


EARTH_RADIUS_KM = 6371.0088


def haversine_km(first: tuple[float, float], second: tuple[float, float]) -> float:
    """Great-circle distance for two (latitude, longitude) points."""
    lat1, lon1 = map(radians, first)
    lat2, lon2 = map(radians, second)
    dlat, dlon = lat2 - lat1, lon2 - lon1
    value = sin(dlat / 2) ** 2 + cos(lat1) * cos(lat2) * sin(dlon / 2) ** 2
    return 2 * EARTH_RADIUS_KM * asin(sqrt(min(1.0, value)))


def point(location: dict) -> tuple[float, float]:
    return float(location["latitude"]), float(location["longitude"])


def build_graph(
    locations: dict[str, dict], neighbors_per_location: int = 4
) -> dict[str, dict[str, float]]:
    """Connect nearby facility points and ensure every location is reachable.

    The SQL seed contains facility coordinates, not road intersections or road links.
    Therefore these edges are straight-line estimates between nearby facilities.
    """
    nodes = sorted(locations)
    if len(nodes) < 2:
        raise ValueError("At least two locations are required to build the graph.")
    if neighbors_per_location < 1:
        raise ValueError("neighbors_per_location must be at least 1")

    distances = {
        (left, right): haversine_km(point(locations[left]), point(locations[right]))
        for left, right in combinations(nodes, 2)
    }
    graph = {node: {} for node in nodes}

    def add_edge(left: str, right: str) -> None:
        a, b = sorted((left, right))
        weight = distances[(a, b)]
        graph[left][right] = weight
        graph[right][left] = weight

    # Add each location's nearest neighbors to create alternative paths.
    for node in nodes:
        nearest = sorted(
            (other for other in nodes if other != node),
            key=lambda other: (distances[tuple(sorted((node, other)))], other),
        )
        for other in nearest[: min(neighbors_per_location, len(nearest))]:
            add_edge(node, other)

    # Join any disconnected components using the shortest available cross-link.
    while True:
        reached = {nodes[0]}
        stack = [nodes[0]]
        while stack:
            current = stack.pop()
            for neighbor in graph[current]:
                if neighbor not in reached:
                    reached.add(neighbor)
                    stack.append(neighbor)
        if len(reached) == len(nodes):
            break
        _, left, right = min(
            (distances[tuple(sorted((left, right)))], left, right)
            for left in reached
            for right in nodes
            if right not in reached
        )
        add_edge(left, right)

    return graph
