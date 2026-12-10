
import { useEffect } from "react";
import L from "leaflet";

import {
  MapContainer,
  Marker,
  Polyline,
  TileLayer,
  Tooltip,
  ZoomControl,
  useMap,
} from "react-leaflet";

import "leaflet/dist/leaflet.css";
import { ALGORITHMS } from "../utils/algorithms";

// Original OpenStreetMap style
const TILE_URL =
  "https://tile.openstreetmap.org/{z}/{x}/{y}.png";

const ATTRIBUTION =
  '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors';

// Convert backend coordinates into Leaflet coordinates
const toLatLng = (point) => {
  if (Array.isArray(point)) {
    return [Number(point[0]), Number(point[1])];
  }

  return [
    Number(point?.lat ?? point?.latitude),
    Number(point?.lng ?? point?.lon ?? point?.longitude),
  ];
};

// Check that coordinates are valid
const isValidPoint = (point) =>
  Array.isArray(point) &&
  point.length === 2 &&
  Number.isFinite(point[0]) &&
  Number.isFinite(point[1]) &&
  Math.abs(point[0]) <= 90 &&
  Math.abs(point[1]) <= 180;

// Convert and preserve ALL route points in their original order
const getRoutePositions = (route) =>
  (route?.path ?? [])
    .map(toLatLng)
    .filter(isValidPoint);

// Original custom map markers
const pin = (color) =>
  L.divIcon({
    className: "",
    html: `<span class="map-pin" style="background:${color}"></span>`,
    iconSize: [22, 22],
    iconAnchor: [11, 11],
  });

const pickupIcon = pin("var(--color-accent)");
const dropoffIcon = pin("var(--primary)");

// Automatically adjust map bounds whenever selected route changes
function FitRouteBounds({ positions }) {
  const map = useMap();

  useEffect(() => {
    if (!positions.length) return;

    const bounds = L.latLngBounds(positions);

    map.fitBounds(bounds, {
      padding: [56, 56],
      maxZoom: 17,
      animate: true,
      duration: 0.5,
    });
  }, [map, positions]);

  return null;
}

function RouteMap({ restaurant, charity, routes = [], selected }) {
  const current = routes.find(
    (route) => route.algorithm === selected
  );

  // Selected route coordinates
  const currentPositions = getRoutePositions(current);

  // Pickup and drop-off coordinates
  const pickupPosition = toLatLng(restaurant);
  const dropoffPosition = toLatLng(charity);

  const validPickup = isValidPoint(pickupPosition);
  const validDropoff = isValidPoint(dropoffPosition);

  // Include all routes and endpoints in map bounds
  const mapPositions = [
    ...currentPositions,
    ...(validPickup ? [pickupPosition] : []),
    ...(validDropoff ? [dropoffPosition] : []),
  ];

  if (!mapPositions.length) {
    return (
      <div className="flex h-80 items-center justify-center rounded-xl border border-line bg-elevated text-sm text-muted">
        No valid route coordinates available.
      </div>
    );
  }

  return (
    <div className="relative isolate overflow-hidden rounded-xl border border-line">
      <MapContainer
        bounds={L.latLngBounds(mapPositions)}
        boundsOptions={{ padding: [56, 56] }}
        zoomControl={false}
        scrollWheelZoom={false}
        className="h-80 w-full sm:h-96"
      >
        {/* Original OpenStreetMap tiles */}
        <TileLayer
          url={TILE_URL}
          attribution={ATTRIBUTION}
          maxZoom={19}
        />

        <ZoomControl position="bottomright" />

        {/* Update zoom and bounds when changing algorithms */}
        <FitRouteBounds positions={mapPositions} />

        {/* Alternative routes */}
        {routes
          .filter((route) => route.algorithm !== selected)
          .map((route) => {
            const positions = getRoutePositions(route);

            if (positions.length < 2) return null;

            return (
              <Polyline
                key={route.algorithm}
                positions={positions}
                pathOptions={{
                  color: "#888",
                  weight: 3,
                  dashArray: "6 8",
                  opacity: 0.8,
                  lineCap: "round",
                  lineJoin: "round",
                }}
              />
            );
          })}

        {/* Selected route */}
        {currentPositions.length >= 2 && (
          <>
            {/* Original white route outline */}
            <Polyline
              key={`${selected}-casing`}
              positions={currentPositions}
              pathOptions={{
                color: "#fff",
                weight: 10,
                opacity: 0.9,
                lineCap: "round",
                lineJoin: "round",
              }}
            />

            {/* Original green main route */}
            <Polyline
              key={`${selected}-main`}
              positions={currentPositions}
              pathOptions={{
                color: "#245C45",
                weight: 5,
                opacity: 1,
                lineCap: "round",
                lineJoin: "round",
              }}
            />
          </>
        )}

        {/* Restaurant pickup */}
        {validPickup && (
          <Marker
            position={pickupPosition}
            icon={pickupIcon}
            zIndexOffset={1000}
          >
            <Tooltip permanent direction="top" offset={[0, -12]}>
              Pickup · {restaurant.name}
            </Tooltip>
          </Marker>
        )}

        {/* Charity drop-off */}
        {validDropoff && (
          <Marker
            position={dropoffPosition}
            icon={dropoffIcon}
            zIndexOffset={1000}
          >
            <Tooltip permanent direction="top" offset={[0, -12]}>
              Drop-off · {charity.name}
            </Tooltip>
          </Marker>
        )}
      </MapContainer>

      {/* Route information */}
      {current && (
        <div className="absolute left-3 top-3 z-[1000] rounded-xl border border-line bg-card/95 px-3 py-2 text-sm shadow-bar backdrop-blur">
          <p className="font-semibold">
            {ALGORITHMS[current.algorithm]?.label ?? current.algorithm} route
          </p>

          <p className="text-muted">
            {current.distanceKm ?? "—"} km
            {" · "}
            {current.nodesExplored ?? "—"} nodes explored
          </p>
        </div>
      )}

      {/* No route points */}
      {currentPositions.length < 2 && (
        <div className="absolute bottom-3 left-3 z-[1000] rounded-lg bg-card/95 px-3 py-2 text-xs text-muted shadow-md">
          Route geometry is unavailable.
        </div>
      )}
    </div>
  );
}

export default RouteMap;
