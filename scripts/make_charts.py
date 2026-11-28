"""
Makes the two memo charts for the UPI Bank Reliability Analysis project.

Run from the PROJECT ROOT (the folder that contains data/ and reports/):
    python scripts/make_charts.py

Input : data/processed/remitter_clean.csv
Output: reports/figures/system_td_vs_volume.png
        reports/figures/fix_first_excess_failures.png
"""
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.dates as mdates
import matplotlib.pyplot as plt
import pandas as pd

os.makedirs("reports/figures", exist_ok=True)

# ---------- load and prepare ----------
rem = pd.read_csv("data/processed/remitter_clean.csv", parse_dates=["date"])
rem = rem[~rem["bank"].str.startswith("UNIDENTIFIED")].copy()   # Rule 10
rem["est_failed_mn"] = rem["volume_mn"] * rem["td_pct"] / 100

# ---------- chart 1: system-wide weighted TD% vs volume ----------
m = (rem.groupby("date")
        .agg(volume=("volume_mn", "sum"), failed=("est_failed_mn", "sum"))
        .assign(td=lambda d: 100 * d["failed"] / d["volume"]))
m["td_roll3"] = m["td"].rolling(3).mean()

y = (rem.assign(year=rem["date"].dt.year)
        .groupby("year")
        .agg(volume=("volume_mn", "sum"), failed=("est_failed_mn", "sum")))
y["td"] = 100 * y["failed"] / y["volume"]
print(y.round(3))
print("total est. failed (Mn):", round(rem["est_failed_mn"].sum(), 1))

fig, ax1 = plt.subplots(figsize=(11, 5.8))
ax1.bar(m.index, m["volume"], width=20, alpha=0.3, color="tab:blue",
        label="Monthly volume, Mn (left axis)")
ax1.set_ylabel("Monthly volume (Mn)")

ax2 = ax1.twinx()
ax2.plot(m.index, m["td"], color="crimson", marker="o", markersize=4,
         linewidth=1, alpha=0.6, label="Weighted TD % (right axis)")
ax2.plot(m.index, m["td_roll3"], color="darkred", linewidth=2.5,
         label="3-month average")
ax2.axhline(1, color="black", linestyle="--", linewidth=1,
            label="NPCI 1% TD target")
ax2.set_ylim(0, 2.6)
ax2.set_ylabel("Weighted TD %")

for yr, row in y.iterrows():
    ax2.text(pd.Timestamp(f"{yr}-07-01"), 2.45, f"{yr}: {row['td']:.2f}%",
             ha="center", fontsize=10, fontweight="bold")

ax1.xaxis.set_major_locator(mdates.MonthLocator(bymonth=[1, 7]))
ax1.xaxis.set_major_formatter(mdates.DateFormatter("%b %Y"))

h1, l1 = ax1.get_legend_handles_labels()
h2, l2 = ax2.get_legend_handles_labels()
ax1.legend(h1 + h2, l1 + l2, loc="upper center", bbox_to_anchor=(0.5, -0.08),
           ncol=4, frameon=False, fontsize=9)
ax1.set_title("UPI remitter banks: volume up about 3x since Jan 2022, "
              "technical decline rate down by more than half")
fig.text(0.01, 0.005,
         "Source: NPCI bank-wise UPI statistics, top-50 remitter banks, "
         "Jan 2022 to Nov 2024. Failures estimated as volume x TD%. "
         "2024 = Jan to Nov.", fontsize=8, color="grey")
fig.tight_layout(rect=(0, 0.03, 1, 1))
plt.savefig("reports/figures/system_td_vs_volume.png", dpi=150, bbox_inches="tight")
plt.close(fig)

# ---------- chart 2: where to fix first ----------
recent = rem[rem["date"] >= "2023-12-01"]
g = (recent.groupby("bank")
           .agg(months=("date", "nunique"),
                vol=("volume_mn", "sum"),
                failed=("est_failed_mn", "sum")))
g = g[g["months"] >= 6]                                   # min 6 recent months
g["td"] = 100 * g["failed"] / g["vol"]
g["excess"] = (g["failed"] - 0.01 * g["vol"]).clip(lower=0)  # above 1% target

top = g.sort_values("excess", ascending=False).head(10)
print(top.round(2))
print("total excess:", round(g["excess"].sum(), 1),
      "| total failed:", round(g["failed"].sum(), 1))

fig, ax = plt.subplots(figsize=(10.5, 5.8))
t = top.iloc[::-1]
ax.barh(t.index, t["excess"], color="darkred")
for i, (bank, row) in enumerate(t.iterrows()):
    ax.text(row["excess"] + 0.6, i,
            f"TD {row['td']:.1f}%  |  {row['failed']:.0f} Mn failed",
            va="center", fontsize=9)
ax.set_xlim(0, t["excess"].max() * 1.55)
ax.set_xlabel("Estimated failed transactions above the 1% TD target (Mn)")
ax.set_title("Where to fix first: failures that would disappear if each bank\n"
             "met the 1% TD target (Dec 2023 to Nov 2024, remitter side)")
fig.text(0.01, 0.005,
         "Source: NPCI bank-wise UPI statistics, top-50 remitter banks. "
         "Failures estimated as volume x TD%. Illustrative scale, not a forecast.",
         fontsize=8, color="grey")
fig.tight_layout(rect=(0, 0.03, 1, 1))
plt.savefig("reports/figures/fix_first_excess_failures.png", dpi=150, bbox_inches="tight")
plt.close(fig)

print("charts saved to reports/figures/")
