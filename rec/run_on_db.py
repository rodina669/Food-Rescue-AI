from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from db_loader import load_db, charity_records, donation_record
from scoring import recommend, DEFAULT_WEIGHTS

OUT = Path(__file__).parent / "outputs"
OUT.mkdir(exist_ok=True)
WEIGHT_SETS = {
    "Balanced (default)": DEFAULT_WEIGHTS,
    "Distance-heavy": {"distance": .60, "demand": .15, "capacity": .10, "time": .15},
    "Demand-heavy": {"distance": .10, "demand": .60, "capacity": .15, "time": .15},
    "Nearest only": {"distance": 1.0},
}

restaurants, charities, donations, requests = load_db()
charity_data = charity_records(charities)
charity_by_id = charities.set_index("Id")
accepted = requests[requests.Status == "Accepted"].set_index("DonationId").CharityId.to_dict()
rows = []

for donation in donations.itertuples():
    d = donation_record(donation, restaurants)
    top, excluded = recommend(d, charity_data, top_n=3)
    accepted_id = accepted.get(d["donation_id"])
    accepted_name = charity_by_id.loc[accepted_id, "Name"] if accepted_id in charity_by_id.index else None
    accepted_rank = next((x["rank"] for x in recommend(d, charity_data, top_n=len(charity_data))[0]
                          if x["charity_id"] == accepted_id), None) if accepted_id else None
    excluded_reason = next((x["reason"] for x in excluded if x["charity_id"] == accepted_id), None)
    row = {
        "donation_id": d["donation_id"], "donation_status": donation.Status,
        "restaurant": d["restaurant_name"], "city": d["city"], "meals": d["meals"],
        "food_category": d["food_category"], "shelf_life_hours_at_creation": round(d["time_left_min"] / 60, 2),
        "eligible_charities": len(charity_data) - len(excluded),
        "top1": top[0]["name"] if top else None,
        "top1_score": top[0]["score"] if top else None,
        "top3": " | ".join(x["name"] for x in top),
        "historical_accepted_charity": accepted_name,
        "historical_accepted_rank": accepted_rank,
        "historical_accepted_exclusion_reason": excluded_reason,
    }
    for label, weights in WEIGHT_SETS.items():
        ranked, _ = recommend(d, charity_data, weights=weights, top_n=1)
        row[label] = ranked[0]["name"] if ranked else None
    rows.append(row)

df = pd.DataFrame(rows)
df.to_csv(OUT / "recommendations_all_donations.csv", index=False, encoding="utf-8-sig")

comparison = {name: (df[name] != df["Balanced (default)"]).mean() * 100
              for name in WEIGHT_SETS if name != "Balanced (default)"}
pd.Series(comparison, name="pct_donations_with_different_top1").round(1).to_csv(OUT / "weight_comparison.csv")
fig, ax = plt.subplots(figsize=(7, 4))
ax.bar(list(comparison), list(comparison.values()))
ax.set_ylabel("% of donations with a different top-1")
ax.set_title("Recommendation sensitivity to scoring weights")
plt.xticks(rotation=12, ha="right")
plt.tight_layout(); plt.savefig(OUT / "weights_comparison.png", dpi=160); plt.close()

example = donations.iloc[0]
d = donation_record(example, restaurants)
top, _ = recommend(d, charity_data, top_n=3)
if top:
    factors = ["distance", "demand", "capacity", "time"]
    fig, ax = plt.subplots(figsize=(8, 4.5))
    width = .18
    for i, factor in enumerate(factors):
        ax.bar([j + i * width for j in range(len(top))], [x["factors"][factor] for x in top], width, label=factor)
    ax.set_xticks([j + 1.5 * width for j in range(len(top))])
    ax.set_xticklabels([x["name"][:24] for x in top], fontsize=8)
    ax.set_ylim(0, 1.05); ax.set_ylabel("Normalised factor score")
    ax.set_title(f"Example donation {d['donation_id']}: top-3 factor breakdown")
    ax.legend(); plt.tight_layout(); plt.savefig(OUT / "example_factors.png", dpi=160); plt.close()

accepted_rows = df.dropna(subset=["historical_accepted_charity"])
print(f"Loaded: {len(restaurants)} restaurants, {len(charities)} charities, {len(donations)} donations")
print(f"Donations with no eligible charity: {int(df.top1.isna().sum())}/{len(df)}")
print(f"Historical accepted requests: {len(accepted_rows)}")
print("Historical accepted charity appears in our Top-3: %.1f%% (descriptive comparison only; not accuracy)" %
      (100 * accepted_rows.historical_accepted_rank.le(3).fillna(False).mean() if len(accepted_rows) else 0))
print("Winner changes vs balanced weights:", {k: round(float(v), 1) for k, v in comparison.items()})
print("Outputs saved in:", OUT)
