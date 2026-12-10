import re
from pathlib import Path
import pandas as pd

SQL_PATH = Path(__file__).parent / "data" / "FoodRescueDB_Final_Clean.sql"
INSERT_RE = re.compile(r"^INSERT\s+\[dbo\]\.\[(\w+)\]\s*\((.*?)\)\s*VALUES\s*\((.*)\)\s*$", re.DOTALL)


def _split_top_level(text):
    parts, buf, depth, quoted, i = [], [], 0, False, 0
    while i < len(text):
        ch = text[i]
        if ch == "'":
            if quoted and i + 1 < len(text) and text[i + 1] == "'":
                buf.append("''")
                i += 2
                continue
            quoted = not quoted
        elif not quoted and ch == "(":
            depth += 1
        elif not quoted and ch == ")":
            depth -= 1
        elif not quoted and depth == 0 and ch == ",":
            parts.append("".join(buf).strip())
            buf = []
            i += 1
            continue
        buf.append(ch)
        i += 1
    if buf:
        parts.append("".join(buf).strip())
    return parts


def _parse_value(value):
    if value.upper() == "NULL":
        return None
    cast = re.match(r"CAST\((.*)\s+AS\s+[\w]+(?:\s*\([^)]*\))?\)$", value, re.IGNORECASE | re.DOTALL)
    if cast:
        return _parse_value(cast.group(1).strip())
    if value.startswith("N'") or value.startswith("'"):
        start = 2 if value.startswith("N'") else 1
        return value[start:-1].replace("''", "'")
    try:
        return float(value) if any(x in value for x in ".eE") else int(value)
    except ValueError:
        return value


def _read_tables(sql):
    tables = {}
    for line in sql.splitlines():
        match = INSERT_RE.match(line.strip())
        if not match:
            continue
        table, columns, values = match.groups()
        names = [c.strip().strip("[]") for c in columns.split(",")]
        parsed = [_parse_value(v) for v in _split_top_level(values)]
        if len(names) != len(parsed):
            raise ValueError(f"Column count mismatch in dbo.{table}: {line[:80]}")
        tables.setdefault(table, []).append(dict(zip(names, parsed)))
    return {name: pd.DataFrame(rows) for name, rows in tables.items()}


def load_db(path=SQL_PATH):
    path = Path(path)
    if not path.exists():
        raise FileNotFoundError(f"SQL data file not found: {path}. Keep it in the data/ folder.")
    tables = _read_tables(path.read_text(encoding="utf-8-sig"))
    for name in ("Restaurants", "Charities", "Donations", "DonationRequests"):
        if name not in tables:
            raise ValueError(f"Could not find INSERT data for dbo.{name} in SQL file")
    return tables["Restaurants"], tables["Charities"], tables["Donations"], tables["DonationRequests"]


def charity_records(charities):
    records = []
    for r in charities.itertuples():
        if pd.isna(r.Latitude) or pd.isna(r.Longitude):
            continue
        records.append({"charity_id": int(r.Id), "name": r.Name, "lat": float(r.Latitude), "lng": float(r.Longitude),
                        "demand": int(r.CurrentDemand), "capacity": int(r.Capacity)})
    return records


def donation_record(donation, restaurants):
    match = restaurants.loc[restaurants.Id == donation.RestaurantId]
    if match.empty:
        raise ValueError(f"Restaurant {donation.RestaurantId} not found for donation {donation.Id}")
    rest = match.iloc[0]
    if pd.isna(rest.Latitude) or pd.isna(rest.Longitude):
        raise ValueError(f"Restaurant {rest.Name} has no coordinates")
    try:
        expiry = pd.to_datetime(donation.ExpiryTime)
        created = pd.to_datetime(donation.CreatedAt)
        remaining_min = max(0.0, (expiry - created).total_seconds() / 60)
    except Exception:
        remaining_min = float(donation.ShelfLifeHours) * 60
    return {"donation_id": int(donation.Id), "restaurant_name": rest.Name, "city": rest.City,
            "lat": float(rest.Latitude), "lng": float(rest.Longitude), "meals": int(donation.Quantity),
            "food_category": donation.FoodCategory, "time_left_min": remaining_min}
