import joblib
import numpy as np
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor, RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(42)
n = 400
purchase_cost = rng.uniform(500, 4000, n)
avg_competitor_price = purchase_cost * rng.uniform(1.25, 1.75, n)
demand_index = rng.uniform(0.7, 1.5, n)
season_code = rng.integers(0, 3, n)  # 0: normal, 1: festive, 2: clearance

next_price = (
    0.45 * avg_competitor_price
    + 0.35 * purchase_cost * 1.25
    + 180.0 * demand_index
    + np.where(season_code == 1, 120.0, np.where(season_code == 2, -90.0, 0.0))
    + rng.normal(0, 35, n)
)

X = pd.DataFrame({
    "purchase_cost": purchase_cost,
    "avg_competitor_price": avg_competitor_price,
    "demand_index": demand_index,
    "season_code": season_code,
})
y = next_price

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

models = {
    "LinearRegression": LinearRegression(),
    "RandomForestRegressor": RandomForestRegressor(n_estimators=120, random_state=42),
    "GradientBoostingRegressor": GradientBoostingRegressor(random_state=42),
}

best_name = None
best_model = None
best_rmse = float("inf")
metrics_report = {}

for name, model in models.items():
    model.fit(X_train, y_train)
    preds = model.predict(X_test)
    mae = float(mean_absolute_error(y_test, preds))
    rmse = float(np.sqrt(mean_squared_error(y_test, preds)))
    r2 = float(r2_score(y_test, preds))
    metrics_report[name] = {"mae": round(mae, 2), "rmse": round(rmse, 2), "r2": round(r2, 4)}
    if rmse < best_rmse:
        best_rmse = rmse
        best_name = name
        best_model = model

joblib.dump({"model": best_model, "model_name": best_name, "metrics": metrics_report}, "pricenova_model.joblib")
print("Saved best model:", best_name, metrics_report[best_name])
