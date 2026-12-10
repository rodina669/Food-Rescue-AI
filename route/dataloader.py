"""Read current restaurant and charity locations directly from SQL Server."""

from __future__ import annotations

import os

import pyodbc


class LocationDatabaseError(RuntimeError):
    """Raised when live location data cannot be read from SQL Server."""


def load_locations() -> dict[str, dict]:
    """Fetch current, coordinate-backed facility locations from the database."""
    connection_string = os.getenv("FOODRESCUE_DB_CONNECTION_STRING")
    if not connection_string:
        raise LocationDatabaseError(
            "FOODRESCUE_DB_CONNECTION_STRING is not set. Configure the SQL Server connection first."
        )

    try:
        connection = pyodbc.connect(connection_string, timeout=5)
    except pyodbc.Error as exc:
        raise LocationDatabaseError(
            "Could not connect to the FoodRescueDB SQL Server. Check the connection settings and server status."
        ) from exc

    locations: dict[str, dict] = {}
    try:
        cursor = connection.cursor()
        cursor.execute(
            """
            SELECT [Id], [Name], [SourceType], [City], [Latitude], [Longitude]
            FROM [dbo].[Restaurants]
            WHERE [City] IS NOT NULL
              AND [Latitude] IS NOT NULL
              AND [Longitude] IS NOT NULL
              AND [Name] NOT LIKE N'Test %'
            """
        )
        for row in cursor.fetchall():
            entity_id = int(row.Id)
            node_id = location_id("restaurant", entity_id)
            locations[node_id] = {
                "node_id": node_id,
                "entity_type": "restaurant",
                "entity_id": entity_id,
                "name": row.Name,
                "source_type": row.SourceType,
                "city": str(row.City).strip(),
                "latitude": float(row.Latitude),
                "longitude": float(row.Longitude),
            }

        cursor.execute(
            """
            SELECT [Id], [Name], [City], [Latitude], [Longitude]
            FROM [dbo].[Charities]
            WHERE [City] IS NOT NULL
              AND [Latitude] IS NOT NULL
              AND [Longitude] IS NOT NULL
              AND [Name] NOT LIKE N'Test %'
            """
        )
        for row in cursor.fetchall():
            entity_id = int(row.Id)
            node_id = location_id("charity", entity_id)
            locations[node_id] = {
                "node_id": node_id,
                "entity_type": "charity",
                "entity_id": entity_id,
                "name": row.Name,
                "source_type": None,
                "city": str(row.City).strip(),
                "latitude": float(row.Latitude),
                "longitude": float(row.Longitude),
            }
    except pyodbc.Error as exc:
        raise LocationDatabaseError(
            "Could not read location rows from dbo.Restaurants and dbo.Charities."
        ) from exc
    finally:
        connection.close()

    if not any(row["entity_type"] == "restaurant" for row in locations.values()):
        raise LocationDatabaseError("No restaurant rows with coordinates were found in the database.")
    if not any(row["entity_type"] == "charity" for row in locations.values()):
        raise LocationDatabaseError("No charity rows with coordinates were found in the database.")
    return dict(sorted(locations.items()))


def location_id(entity_type: str, entity_id: int) -> str:
    if entity_type not in {"restaurant", "charity"}:
        raise ValueError("entity_type must be 'restaurant' or 'charity'")
    return f"{entity_type}:{int(entity_id)}"
