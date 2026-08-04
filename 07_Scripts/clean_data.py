import pandas as pd

raw="../01_Raw_Data/"

lines=pd.read_excel(raw + "Furniture_MasterData_RAW.xlsx", sheet_name="Lines")
products = pd.read_excel(raw + "Furniture_MasterData_RAW.xlsx", sheet_name="Products")
machines = pd.read_excel(raw + "Furniture_MasterData_RAW.xlsx", sheet_name="Machines")

shifts = pd.read_excel(raw + "Furniture_TransactionalData_RAW.xlsx", sheet_name="Shifts")
resources = pd.read_excel(raw + "Furniture_TransactionalData_RAW.xlsx", sheet_name="Resources")
production = pd.read_excel(raw + "Furniture_TransactionalData_RAW.xlsx", sheet_name="Production")

production["Shift"]=production["Shift"].astype(str).str.strip().str.title()

production["LineID"] = production["LineID"].astype(str).str.strip().str.upper()
production["LineID"] = production["LineID"].replace(
    {"1": "L1", "2": "L2", "3": "L3", "LINE1": "L1", "LINE2": "L2", "LINE3": "L3"}
)
production["Date"] = pd.to_datetime(production["Date"], errors="coerce", format="mixed")

production["Output"] = pd.to_numeric(production["Output"], errors="coerce")
production["DefectiveUnits"] = pd.to_numeric(production["DefectiveUnits"], errors="coerce")

production = production[(production["Output"].isna()) | (production["Output"] >= 0)]
production = production[(production["DefectiveUnits"].isna()) | (production["DefectiveUnits"] >= 0)]

production["Output"] = production["Output"].fillna(production["Output"].median())
production["Output"] = production["Output"].round().astype(int)
production["DefectiveUnits"] = production["DefectiveUnits"].fillna(0)
production["DefectiveUnits"] = production["DefectiveUnits"].round().astype(int)

production = production.drop_duplicates()

products["CostPerUnit"] = products["CostPerUnit"].astype(str).str.replace("$", "", regex=False)
products["CostPerUnit"] = pd.to_numeric(products["CostPerUnit"], errors="coerce")
products = products.drop_duplicates(subset="ProductID", keep="first")

machines["Status"] = machines["Status"].astype(str).str.strip().str.title()
machines["Status"] = machines["Status"].replace({"Run": "Running", "Under Repair": "Under Repair"})

def normalize_utilization(v):
    if isinstance(v, str) and "%" in v:
        return float(v.replace("%", "")) / 100
    return v

machines["UtilizationRate"] = machines["UtilizationRate"].apply(normalize_utilization)
machines["UtilizationRate"] = pd.to_numeric(machines["UtilizationRate"], errors="coerce")
machines["UtilizationRate"] = machines["UtilizationRate"].fillna(machines["UtilizationRate"].median())

machines["RepairTime"] = pd.to_numeric(machines["RepairTime"], errors="coerce")
machines["RepairTime"] = machines["RepairTime"].fillna(machines["RepairTime"].median())

shifts["TotalLaborHours"] = shifts["TotalLaborHours"].astype(str).str.replace(" hrs", "", regex=False)
shifts["TotalLaborHours"] = pd.to_numeric(shifts["TotalLaborHours"], errors="coerce")
shifts["IdleHours"] = pd.to_numeric(shifts["IdleHours"], errors="coerce")
shifts["IdleHours"] = shifts["IdleHours"].fillna(0)
shifts = shifts.drop_duplicates(subset="ShiftID", keep="first")

resources["Type"] = resources["Type"].astype(str).str.strip().str.title()
resources["Cost"] = pd.to_numeric(resources["Cost"], errors="coerce")
resources["Cost"] = resources["Cost"].abs()
resources["Cost"] = resources["Cost"].fillna(resources["Cost"].median())
resources["ActualUsage"] = pd.to_numeric(resources["ActualUsage"], errors="coerce")
resources["ActualUsage"] = resources["ActualUsage"].abs()

out="../02_Clean_Data/"

lines.to_csv(out + "lines_clean.csv", index=False)
products.to_csv(out + "products_clean.csv", index=False)
machines.to_csv(out + "machines_clean.csv", index=False)
shifts.to_csv(out + "shifts_clean.csv", index=False)
resources.to_csv(out + "resources_clean.csv", index=False)
production.to_csv(out + "production_clean.csv", index=False)

import os
print(os.listdir(out))