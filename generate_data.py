"""Generates SYNTHETIC hiring data for a portfolio project. No real people or companies."""
import numpy as np, pandas as pd
rng = np.random.default_rng(42)

titles = [("Data Analyst","Data"),("Software Engineer","Engineering"),("QA Tester","Engineering"),
          ("Sales Executive","Sales"),("Customer Support Associate","Support"),("HR Recruiter","HR"),
          ("Marketing Associate","Marketing"),("Product Analyst","Product")]
jobs = []
for i in range(1, 41):
    t, d = titles[rng.integers(len(titles))]
    posted = pd.Timestamp("2026-01-01") + pd.Timedelta(days=int(rng.integers(0, 240)))
    jobs.append((i, t, d, rng.choice(["Hyderabad","Bengaluru","Pune"], p=[.6,.25,.15]), posted.date()))
jobs = pd.DataFrame(jobs, columns=["job_id","job_title","department","city","posted_date"])

sources = ["LinkedIn","Naukri","Indeed","Referral","Company Website"]
src_p = [.32,.30,.18,.08,.12]
src_bonus = dict(zip(sources, [0, -.2, -.3, .8, .3]))
apps, offers = [], []
aid = 0
for j in jobs.itertuples():
    for _ in range(int(rng.integers(40, 221))):
        aid += 1
        src = rng.choice(sources, p=src_p)
        applied = pd.Timestamp(j.posted_date) + pd.Timedelta(days=int(rng.integers(0, 30)))
        quality = rng.normal(0, 1) + src_bonus[src]
        score = int(np.clip(round(58 + 13*quality + rng.normal(0, 9)), 5, 99))
        stage = "Applied"
        # recruiters lean on the AI score, but sometimes pick low scorers too
        if rng.random() < 1/(1+np.exp(-(score-70)/6))*.8 + .05:
            stage = "Shortlisted"
            if rng.random() < .65:
                stage = "Interviewed"
                if rng.random() < 1/(1+np.exp(-(quality-1.6)*1.6)):
                    stage = "Offered"
                    offered = applied + pd.Timedelta(days=int(rng.integers(12, 46)))
                    status = "Accepted" if rng.random() < (.85 if src=="Referral" else .68) else "Declined"
                    offers.append((aid, offered.date(), status))
        apps.append((aid, j.job_id, src, applied.date(), score, stage))
apps = pd.DataFrame(apps, columns=["application_id","job_id","source","applied_date","ai_score","stage_reached"])
offers = pd.DataFrame(offers, columns=["application_id","offer_date","offer_status"])

# deliberate mess to practise cleaning
idx = rng.choice(apps.index, 200, replace=False)
apps.loc[idx[:120], "source"] = apps.loc[idx[:120], "source"].map(lambda s: f" {s.lower()} ")
apps["ai_score"] = apps["ai_score"].astype("Int64")
apps.loc[idx[120:], "ai_score"] = pd.NA
dups = apps.sample(60, random_state=1)
apps = pd.concat([apps, dups]).sample(frac=1, random_state=2)

jobs.to_csv("jobs.csv", index=False); apps.to_csv("applications.csv", index=False); offers.to_csv("offers.csv", index=False)
