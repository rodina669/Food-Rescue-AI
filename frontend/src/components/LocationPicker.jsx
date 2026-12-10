import { useState } from "react";
import L from "leaflet";
import { MapContainer, Marker, TileLayer, useMapEvents } from "react-leaflet";
import { CheckCircle2, LocateFixed, MousePointerClick } from "lucide-react";
import "leaflet/dist/leaflet.css";

const CAIRO = [30.0444, 31.2357];

const pin = L.divIcon({
  className: "",
  html: '<span class="map-pin" style="background:var(--primary)"></span>',
  iconSize: [22, 22],
  iconAnchor: [11, 11],
});

function ClickHandler({ onPick }) {
  useMapEvents({
    click: (e) => onPick({ lat: e.latlng.lat, lng: e.latlng.lng }),
  });
  return null;
}

// value: { lat, lng } أو null  |  onChange: بتاخد { lat, lng }  |  invalid: بيلوّن الإطار أحمر
function LocationPicker({ value, onChange, invalid = false }) {
  const [map, setMap] = useState(null);
  const [locating, setLocating] = useState(false);
  const [error, setError] = useState("");

  const locateMe = () => {
    if (!navigator.geolocation) {
      setError("Your browser doesn't support location.");
      return;
    }
    setLocating(true);
    setError("");
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => {
        const p = { lat: coords.latitude, lng: coords.longitude };
        onChange(p);
        map?.flyTo([p.lat, p.lng], 16);
        setLocating(false);
      },
      () => {
        setError("Couldn't get your location. Allow access or pick a point on the map.");
        setLocating(false);
      },
      { enableHighAccuracy: true, timeout: 10000 }
    );
  };

  return (
    <div>
      <div
        className={`relative isolate overflow-hidden rounded-xl border ${
          invalid ? "border-red-500/60" : "border-line"
        }`}
      >
        <MapContainer
          ref={setMap}
          center={value ? [value.lat, value.lng] : CAIRO}
          zoom={value ? 15 : 12}
          className="h-56 w-full sm:h-64"
        >
          <TileLayer
            url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
            attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
            maxZoom={19}
          />
          <ClickHandler onPick={onChange} />
          {value && (
            <Marker
              position={[value.lat, value.lng]}
              icon={pin}
              draggable
              eventHandlers={{
                dragend: (e) => {
                  const { lat, lng } = e.target.getLatLng();
                  onChange({ lat, lng });
                },
              }}
            />
          )}
        </MapContainer>

        {/* زرار الموقع فوق الخريطة */}
        <button
          type="button"
          onClick={locateMe}
          disabled={locating}
          className="absolute right-3 top-3 z-[1000] inline-flex items-center gap-1.5 rounded-lg border border-line bg-card/95 px-3 py-1.5 text-xs font-semibold text-ink shadow-bar backdrop-blur transition hover:bg-elevated disabled:opacity-60"
        >
          <LocateFixed size={14} /> {locating ? "Locating..." : "Use my location"}
        </button>

        {/* تلميح بيختفي لما يتحدد مكان */}
        {!value && (
          <div className="pointer-events-none absolute inset-x-0 bottom-3 z-[1000] flex justify-center">
            <span className="inline-flex items-center gap-1.5 rounded-full bg-card/95 px-3 py-1.5 text-xs font-medium text-muted shadow-bar backdrop-blur">
              <MousePointerClick size={14} /> Tap the map to drop a pin
            </span>
          </div>
        )}
      </div>

      <div className="mt-3 flex flex-wrap items-center gap-x-2 gap-y-1 text-sm">
        {value ? (
          <>
            <CheckCircle2 size={16} className="text-brand" />
            <span className="font-medium">Location selected</span>
            <span className="text-xs text-muted">
              {value.lat.toFixed(5)}, {value.lng.toFixed(5)}
            </span>
          </>
        ) : (
          <span className="text-muted">No location selected yet</span>
        )}
      </div>

      {error && <p className="mt-1 text-xs text-red-500">{error}</p>}
    </div>
  );
}

export default LocationPicker;