"""Draw the README chart from results/04_promise_gap.csv."""
import matplotlib.pyplot as plt
import pandas as pd

df = pd.read_csv("results/04_promise_gap.csv")
colors = ["#257de0" if i <= 4 else "#ec4647" for i in df.gap_bucket_id]

plt.rcParams["font.family"] = "DejaVu Sans"
fig, ax = plt.subplots(figsize=(10, 5), dpi=160, facecolor="#ffffff")
ax.set_facecolor("#ffffff")
ax.bar(df.gap_bucket, df.avg_score, color=colors, width=0.6)
for i, (score, n) in enumerate(zip(df.avg_score, df.orders)):
    ax.text(i, score + 0.07, f"{score:.2f}", ha="center", fontsize=12, color="#0b0b0b")
ax.set_xticks(range(len(df)), [f"{b}\nn={n:,}" for b, n in zip(df.gap_bucket, df.orders)],
              fontsize=9, color="#52514e")
ax.set_ylim(0, 5)
ax.set_yticks([])
ax.tick_params(length=0)
for side in ["top", "right", "left"]:
    ax.spines[side].set_visible(False)
ax.spines["bottom"].set_color("#c3c2b7")
fig.suptitle("Missing the promised date costs far more than beating it earns",
             x=0.03, ha="left", fontsize=14, fontweight="bold", color="#0b0b0b")
ax.set_title("Average review score (1 to 5) by delivery date relative to the promised date",
             loc="left", fontsize=10, color="#52514e", pad=10)
fig.subplots_adjust(left=0.03, right=0.98, top=0.84, bottom=0.14)
fig.savefig("images/promise_gap.png", facecolor=fig.get_facecolor())
