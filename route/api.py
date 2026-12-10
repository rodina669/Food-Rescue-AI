"""FastAPI endpoints for coordinate-based route optimization with live SQL data."""

from __future__ import annotations

from typing import Literal

import folium
from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import HTMLResponse
from pydantic import BaseModel, Field

from algorithms import astar, bfs, ucs
from comparison import compare
from dataloader import LocationDatabaseError, load_locations
from graph import build_graph, haversine_km, point


app = FastAPI(
    title="Food Rescue Route Optimization API",
    description=(
        "Accepts start and goal coordinates, reads current facility locations from SQL Server, "
        "and returns the lowest-distance result after running BFS, UCS, and A*. Graph links are estimated straight-line distances, "
        "not road directions."
    ),
    version="3.0.0",
)


class Coordinate(BaseModel):
    lat: float = Field(..., ge=-90, le=90)
    lng: float = Field(..., ge=-180, le=180)


class RouteRequest(BaseModel):
    start: Coordinate
    goal: Coordinate


class PathPoint(BaseModel):
    lat: float
    lng: float


class AlgorithmResult(BaseModel):
    algorithm: Literal["astar", "ucs", "bfs"]
    distanceKm: float
    nodesExplored: int
    path: list[PathPoint]


def _load_current_locations() -> dict[str, dict]:
    try:
        return load_locations()
    except LocationDatabaseError as exc:
        raise HTTPException(status_code=503, detail=str(exc)) from exc


def _load_current_graph() -> tuple[dict[str, dict], dict[str, dict[str, float]]]:
    current_locations = _load_current_locations()
    try:
        current_graph = build_graph(current_locations)
    except ValueError as exc:
        raise HTTPException(status_code=503, detail=f"Could not build route graph: {exc}") from exc
    return current_locations, current_graph


def _public_location(node_id: str, locations: dict[str, dict]) -> dict:
    row = locations[node_id]
    return {
        "node_id": node_id,
        "entity_type": row["entity_type"],
        "entity_id": row["entity_id"],
        "name": row["name"],
        "city": row["city"],
        "latitude": row["latitude"],
        "longitude": row["longitude"],
    }


def _add_request_endpoints(
    base_locations: dict[str, dict],
    base_graph: dict[str, dict[str, float]],
    start: Coordinate,
    goal: Coordinate,
) -> tuple[dict[str, dict], dict[str, dict[str, float]], str, str]:
    locations = dict(base_locations)
    graph = {node: neighbors.copy() for node, neighbors in base_graph.items()}
    start_node, goal_node = "request:start", "request:goal"
    endpoint_rows = {
        start_node: ("start", start.lat, start.lng),
        goal_node: ("goal", goal.lat, goal.lng),
    }

    for node_id, (label, lat, lng) in endpoint_rows.items():
        locations[node_id] = {
            "node_id": node_id,
            "entity_type": f"request_{label}",
            "entity_id": None,
            "name": label.title(),
            "source_type": None,
            "city": None,
            "latitude": lat,
            "longitude": lng,
        }
        graph[node_id] = {}
        endpoint_point = (lat, lng)
        nearest = sorted(
            base_locations,
            key=lambda facility: (
                haversine_km(endpoint_point, point(base_locations[facility])),
                facility,
            ),
        )[: min(4, len(base_locations))]
        for facility in nearest:
            weight = haversine_km(endpoint_point, point(base_locations[facility]))
            graph[node_id][facility] = weight
            graph[facility][node_id] = weight

    return locations, graph, start_node, goal_node


def _find_route(
    graph: dict[str, dict[str, float]],
    locations: dict[str, dict],
    start: str,
    goal: str,
    algorithm: str,
) -> dict:
    heuristic = lambda node: haversine_km(point(locations[node]), point(locations[goal]))
    if algorithm == "bfs":
        result = bfs(graph, start, goal)
    elif algorithm == "ucs":
        result = ucs(graph, start, goal)
    else:
        result = astar(graph, start, goal, heuristic)
    if result["route"] is None:
        raise HTTPException(status_code=404, detail="No route found")
    result["route_details"] = [_public_location(node, locations) for node in result["route"]]
    return result


def _comparison_response(
    graph: dict[str, dict[str, float]],
    locations: dict[str, dict],
    start: str,
    goal: str,
) -> list[dict]:
    raw_results = compare(graph, locations, start, goal)
    results_by_algorithm = {row["algorithm"]: row for row in raw_results}
    response = []
    for algorithm in ("astar", "ucs", "bfs"):
        result = results_by_algorithm[algorithm]
        route = result["route"] or []
        response.append(
            {
                "algorithm": algorithm,
                "distanceKm": result["total_distance_km"],
                "nodesExplored": result["explored_nodes"],
                "path": [
                    {"lat": locations[node]["latitude"], "lng": locations[node]["longitude"]}
                    for node in route
                ],
            }
        )
    return response


@app.get("/")
def home() -> dict:
    return {
        "message": "Food Rescue Route Optimization API",
        "docs": "/docs",
        "route": "POST /route",
        "cities": "/cities",
        "restaurants": "/restaurants",
        "charities": "/charities",
        "distance_note": "Graph links are estimated straight-line distances, not road directions.",
    }


@app.get("/cities")
def get_cities() -> dict:
    locations = _load_current_locations()
    cities = sorted({row["city"] for row in locations.values()})
    return {
        "cities": [
            {
                "city": city,
                "restaurants_count": sum(
                    1 for row in locations.values()
                    if row["city"] == city and row["entity_type"] == "restaurant"
                ),
                "charities_count": sum(
                    1 for row in locations.values()
                    if row["city"] == city and row["entity_type"] == "charity"
                ),
            }
            for city in cities
        ]
    }


@app.get("/restaurants")
def get_restaurants(city: str | None = None) -> dict:
    locations = _load_current_locations()
    rows = [row for row in locations.values() if row["entity_type"] == "restaurant"]
    if city:
        rows = [row for row in rows if row["city"].casefold() == city.strip().casefold()]
    return {"restaurants": [_public_location(row["node_id"], locations) for row in rows]}


@app.get("/charities")
def get_charities(city: str | None = None) -> dict:
    locations = _load_current_locations()
    rows = [row for row in locations.values() if row["entity_type"] == "charity"]
    if city:
        rows = [row for row in rows if row["city"].casefold() == city.strip().casefold()]
    return {"charities": [_public_location(row["node_id"], locations) for row in rows]}


@app.post("/route", response_model=AlgorithmResult)
def optimize_route(request: RouteRequest) -> dict:
    base_locations, base_graph = _load_current_graph()
    locations, graph, start, goal = _add_request_endpoints(
        base_locations, base_graph, request.start, request.goal
    )
    results = _comparison_response(graph, locations, start, goal)
    algorithm_priority = {"astar": 0, "ucs": 1, "bfs": 2}
    return min(
        results,
        key=lambda result: (
            result["distanceKm"],
            result["nodesExplored"],
            algorithm_priority[result["algorithm"]],
        ),
    )


@app.get("/compare", response_model=list[AlgorithmResult])
def compare_routes(
    start_lat: float = Query(..., ge=-90, le=90),
    start_lng: float = Query(..., ge=-180, le=180),
    goal_lat: float = Query(..., ge=-90, le=90),
    goal_lng: float = Query(..., ge=-180, le=180),
) -> list[dict]:
    base_locations, base_graph = _load_current_graph()
    start_coord = Coordinate(lat=start_lat, lng=start_lng)
    goal_coord = Coordinate(lat=goal_lat, lng=goal_lng)
    locations, graph, start, goal = _add_request_endpoints(
        base_locations, base_graph, start_coord, goal_coord
    )
    return _comparison_response(graph, locations, start, goal)


@app.get("/map", response_class=HTMLResponse)
def route_map(
    start_lat: float = Query(..., ge=-90, le=90),
    start_lng: float = Query(..., ge=-180, le=180),
    goal_lat: float = Query(..., ge=-90, le=90),
    goal_lng: float = Query(..., ge=-180, le=180),
    algorithm: Literal["bfs", "ucs", "astar"] = "astar",
) -> str:
    base_locations, base_graph = _load_current_graph()
    start_coord = Coordinate(lat=start_lat, lng=start_lng)
    goal_coord = Coordinate(lat=goal_lat, lng=goal_lng)
    locations, graph, start, goal = _add_request_endpoints(
        base_locations, base_graph, start_coord, goal_coord
    )
    result = _find_route(graph, locations, start, goal, algorithm)
    route = result["route"]
    map_view = folium.Map(location=point(locations[route[0]]), zoom_start=6, control_scale=True)

    for row in locations.values():
        folium.CircleMarker(
            location=point(row),
            radius=4,
            tooltip=f"{row['entity_type'].title()}: {row['name']} ({row['city'] or ''})",
            color="#e76f51" if row["entity_type"].startswith("request_") else (
                "#1f4e79" if row["entity_type"] == "restaurant" else "#2a9d8f"
            ),
            fill=True,
        ).add_to(map_view)

    folium.PolyLine(
        [point(locations[node]) for node in route],
        color="#e76f51",
        weight=5,
        tooltip=f"Estimated {algorithm.upper()} route: {result['total_distance_km']} km",
    ).add_to(map_view)
    return map_view.get_root().render()
