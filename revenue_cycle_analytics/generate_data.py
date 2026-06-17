"""Generate synthetic healthcare claims data for the dbt revenue-cycle project.
Deterministic (fixed seed) so the project is reproducible.
"""
import csv, random, datetime, os

random.seed(42)
os.makedirs("seeds", exist_ok=True)

# ---- reference: denial reasons ----
denial_reasons = [
    ("CO-16", "Claim/service lacks information needed for adjudication", "Administrative"),
    ("CO-29", "Time limit for filing has expired",                       "Timely Filing"),
    ("CO-97", "Service bundled into another service already adjudicated", "Bundling"),
    ("CO-50", "Service not deemed medically necessary",                  "Medical Necessity"),
    ("CO-11", "Diagnosis inconsistent with the procedure",               "Coding"),
    ("CO-18", "Duplicate claim or service",                              "Duplicate"),
    ("CO-45", "Charge exceeds fee schedule / contracted amount",         "Pricing"),
    ("PR-1",  "Deductible amount (patient responsibility)",              "Patient Responsibility"),
]
with open("seeds/raw_denial_reasons.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["denial_reason_code","denial_reason_desc","denial_category"])
    w.writerows(denial_reasons)

# ---- members ----
plan_types = ["ACA Marketplace", "Commercial PPO", "Commercial HMO", "Medicare Advantage"]
states = ["MA","NY","CA","TX","FL","IL","WA","GA"]
n_members = 600
with open("seeds/raw_members.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["member_id","plan_type","risk_score","enrollment_date","state"])
    for i in range(1, n_members+1):
        plan = random.choices(plan_types, weights=[40,25,20,15])[0]
        risk = round(random.uniform(0.4, 3.2), 2)               # risk-adjustment score
        enroll = datetime.date(2023,1,1) + datetime.timedelta(days=random.randint(0, 540))
        w.writerow([f"M{i:05d}", plan, risk, enroll.isoformat(), random.choice(states)])

# ---- providers ----
specialties = ["Behavioral Health","Primary Care","Cardiology","Orthopedics",
               "Radiology","Dermatology","OB/GYN","Endocrinology"]
n_providers = 80
with open("seeds/raw_providers.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["provider_id","specialty","provider_state"])
    for i in range(1, n_providers+1):
        w.writerow([f"P{i:04d}", random.choices(specialties, weights=[22,20,12,12,12,8,8,6])[0],
                    random.choice(states)])

# ---- claims ----
proc_codes = ["90837","99213","99214","93000","73610","11042","59400","36415","80053","85025"]
pos_codes  = ["11","19","21","22","23","02"]   # office, telehealth, inpatient, outpatient, ER
member_ids   = [f"M{i:05d}" for i in range(1, n_members+1)]
provider_ids = [f"P{i:04d}" for i in range(1, n_providers+1)]
payers       = ["PAYER_A","PAYER_B","PAYER_C"]
n_claims = 4000

with open("seeds/raw_claims.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["claim_id","member_id","provider_id","payer_id","procedure_code",
                "place_of_service","service_date","submission_date","adjudication_date",
                "paid_date","claim_status","denial_reason_code","billed_amount",
                "allowed_amount","paid_amount"])
    for i in range(1, n_claims+1):
        service = datetime.date(2024,1,1) + datetime.timedelta(days=random.randint(0, 364))
        sub_lag = random.choices([random.randint(1,10), random.randint(11,25), random.randint(60,120)],
                                 weights=[70,22,8])[0]            # mostly prompt, some late filers
        submission = service + datetime.timedelta(days=sub_lag)
        status = random.choices(["paid","denied","pending"], weights=[71,19,10])[0]
        billed = round(random.uniform(80, 2400), 2)

        adjudication = paid_date = denial = ""
        allowed = paid = ""

        if status == "paid":
            adj_lag = random.randint(5, 30)
            adjudication = (submission + datetime.timedelta(days=adj_lag)).isoformat()
            pay_lag = random.randint(3, 25)
            paid_date = (submission + datetime.timedelta(days=adj_lag + pay_lag)).isoformat()
            allowed = round(billed * random.uniform(0.45, 0.92), 2)
            patient_resp = round(allowed * random.uniform(0.0, 0.25), 2)
            paid = round(allowed - patient_resp, 2)
        elif status == "denied":
            adj_lag = random.randint(5, 28)
            adjudication = (submission + datetime.timedelta(days=adj_lag)).isoformat()
            # timely-filing denials correlate with very late submissions
            if sub_lag >= 60:
                denial = "CO-29"
            else:
                denial = random.choices([c[0] for c in denial_reasons],
                                        weights=[26,4,16,14,14,8,10,8])[0]
            allowed = 0.0
            paid = 0.0
        # pending -> all adjudication fields blank

        w.writerow([f"CLM{i:07d}", random.choice(member_ids), random.choice(provider_ids),
                    random.choice(payers), random.choice(proc_codes), random.choice(pos_codes),
                    service.isoformat(), submission.isoformat(), adjudication, paid_date,
                    status, denial, billed, allowed, paid])

print("seeds written:", os.listdir("seeds"))
