# Smart Route Optimization

The API reads current restaurant and charity location rows directly from the `FoodRescueDB` SQL Server database on each request. It queries `dbo.Restaurants` and `dbo.Charities` and uses only rows with City, Latitude, and Longitude. Rows whose names start with `Test ` are excluded to keep the intended project locations. No database schema change is required.

## Database connection

Install Microsoft ODBC Driver 18 for SQL Server and the Python dependencies. In PowerShell, set a connection string in the same terminal before starting the API. Example for a local SQL Express database using Windows authentication:

```powershell
$env:FOODRESCUE_DB_CONNECTION_STRING = 'Driver={ODBC Driver 18 for SQL Server};Server=.\SQLEXPRESS;Database=FoodRescueDB;Trusted_Connection=yes;TrustServerCertificate=yes;'
```

Use the actual server or instance name provided by the database owner. The login only needs read access to `dbo.Restaurants` and `dbo.Charities`. Keep credentials out of source files. `TrustServerCertificate=yes` is for local development only; a deployed service should use a trusted SQL Server certificate.

## Run on Windows

```powershell
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn api:app --host 127.0.0.1 --port 8001
```

Open `http://127.0.0.1:8001/docs` to try the endpoints. Each route request reloads database locations and rebuilds the graph, so changes to locations in SQL Server are reflected in the next request.

## Route request

`POST /route` accepts the start and goal coordinates directly. The backend can read these coordinates from its restaurant and charity records; IDs and city names are not required in the request.

```json
{
  "start": { "lat": 30.0626, "lng": 31.2197 },
  "goal": { "lat": 30.0561, "lng": 31.3301 }
}
```

The API runs all three algorithms, then `POST /route` returns one result: the one with the lowest `distanceKm`. If distances tie, it chooses the result with fewer `nodesExplored`; a remaining tie prefers A*. The object has `algorithm`, `distanceKm`, `nodesExplored`, and `path`; `path` is a list of `{ "lat": number, "lng": number }` points. `GET /compare` still returns all three results.

## Other endpoints

- `GET /cities` — current cities and counts from SQL Server.
- `GET /restaurants` — current restaurant locations; optional `?city=Cairo` filter.
- `GET /charities` — current charity locations; optional `?city=Cairo` filter.
- `GET /compare?start_lat=...&start_lng=...&goal_lat=...&goal_lng=...` — returns all three comparison results.
- `GET /map?start_lat=...&start_lng=...&goal_lat=...&goal_lng=...&algorithm=astar` — visualize one estimated route.

## Graph limitation

The database contains facility coordinates but no road-intersection or road-edge table. `graph.py` connects each facility to nearby facilities and uses Haversine straight-line distances as edge weights. The API also connects the request's start and goal points to nearby facilities. Paths are estimated location-graph paths, not actual driving directions; intermediate points may be facilities rather than street junctions.
