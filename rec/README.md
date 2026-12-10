# Food Rescue — Smart Donation Matching (Person 3)

## Folder contents
- `scoring.py`: weighted scoring and eligibility rules.
- `db_loader.py`: reads Restaurants, Charities, Donations and DonationRequests from the supplied SQL seed.
- `run_on_db.py`: runs the recommender against the seed data and writes reports to `outputs/`.
- `api.py`: FastAPI endpoint for backend integration.
- `API_CONTRACT.md`: request/response contract and database mapping.
- `data/FoodRescueDB_Final_Clean.sql`: supplied team database seed.

## Setup (VS Code terminal)
```bash
python -m venv .venv
# Windows PowerShell:
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

## Run the database experiment
```bash
python run_on_db.py
```
Reports are saved in `outputs/`.

## Run the API
```bash
uvicorn api:app --reload --port 8001
```
Open `http://127.0.0.1:8001/docs` to test the endpoint.

## Scoring
Default weights: distance 30%, demand 30%, capacity 20%, time 20%. Demand = fit between the charity's need and the donation size; capacity = share of the charity's capacity the donation uses. Charities that cannot receive the full donation are excluded. See `API_CONTRACT.md` for assumptions and limitations.

## Data caveat
The supplied SQL schema has no accepted-food-types field for charities, so the food category is passed through but cannot be matched against charity preferences until the team adds that data. Travel time is estimated, not a real road ETA.
