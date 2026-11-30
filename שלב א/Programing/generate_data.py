import random
from datetime import date, timedelta

OUT_FILE = "bulk_insert_hospitalhrdb.sql"

def rand_date(start_year=1975, end_year=2002):
    start = date(start_year, 1, 1)
    end = date(end_year, 12, 31)
    return start + timedelta(days=random.randint(0, (end - start).days))

def main():
    random.seed(42)
    lines = [
        "USE hospitalhrdb;",
        "SET FOREIGN_KEY_CHECKS = 0;",
        ""
    ]

    # 1. DEPARTMENT (500 rows total -> IDs 1..500)
    buildings = ["Building A", "Building B", "Building C", "Building D", "Tower North"]
    dept_vals = []
    for i in range(1, 501):
        name = f"Department_{i}"
        bldg = random.choice(buildings)
        phone = f"03-{random.randint(5000000, 5999999)}"
        dept_vals.append(f"({i}, '{name}', '{bldg}', '{phone}')")
    lines.append(
        "INSERT IGNORE INTO DEPARTMENT (DepartmentID, DepartmentName, Building, Phone) VALUES\n"
        + ",\n".join(dept_vals)
        + ";\n"
    )

    # 2. ROLE (500 rows total -> IDs 1..500)
    roles = ["Nurse", "Physician", "HR Specialist", "Scheduler", "Pharmacist", "Technician"]
    role_vals = []
    for i in range(1, 501):
        rname = f"{random.choice(roles)}_{i}"
        sal = round(random.uniform(9000, 35000), 2)
        desc = f"Clinical and operational role {i}"
        role_vals.append(f"({i}, '{rname}', {sal}, '{desc}')")
    lines.append(
        "INSERT IGNORE INTO ROLE (RoleID, RoleName, BaseSalary, Description) VALUES\n"
        + ",\n".join(role_vals)
        + ";\n"
    )

    # 3. TRAININGCOURSE (500 rows total -> IDs 1..500)
    providers = ["National Medical Center", "Health Leadership Academy", "Ministry of Health"]
    course_vals = []
    for i in range(1, 501):
        cname = f"Medical_Course_{i}"
        prov = random.choice(providers)
        hours = random.randint(8, 80)
        course_vals.append(f"({i}, '{cname}', '{prov}', {hours})")
    lines.append(
        "INSERT IGNORE INTO TRAININGCOURSE (CourseID, CourseName, Provider, DurationHours) VALUES\n"
        + ",\n".join(course_vals)
        + ";\n"
    )

    # 4. SHIFT (1,200 rows -> IDs 1..1200)
    stypes = ["Morning", "Evening", "Night"]
    shift_vals = []
    base_dt = date(2025, 1, 1)
    for sid in range(1, 1201):
        sdate = base_dt + timedelta(days=sid % 365)
        stype = random.choice(stypes)
        did = random.randint(1, 500)
        shift_vals.append(f"({sid}, '{sdate}', '{stype}', {did})")
    lines.append(
        "INSERT IGNORE INTO SHIFT (ShiftID, ShiftDate, ShiftType, DepartmentID) VALUES\n"
        + ",\n".join(shift_vals)
        + ";\n"
    )

    # 5. EMPLOYEE (800 new rows -> IDs 2001..2800)
    firsts = ["Noa", "Daniel", "Maya", "Omer", "Tamar", "Yael", "David", "Shira", "Avi", "Roni"]
    lasts = ["Cohen", "Levi", "Mizrahi", "Biton", "Avraham", "Katz", "Peretz", "Dahan"]
    emp_vals = []
    for eid in range(2001, 2801):
        fn = random.choice(firsts)
        ln = f"{random.choice(lasts)}_{eid}"
        bday = rand_date(1968, 2001)
        hday = rand_date(2015, 2025)
        status = random.choice(["Active", "Active", "Active", "On Leave"])
        did = random.randint(1, 500)
        rid = random.randint(1, 500)
        emp_vals.append(f"({eid}, '{fn}', '{ln}', '{bday}', '{hday}', '{status}', {did}, {rid})")
    lines.append(
        "INSERT IGNORE INTO EMPLOYEE (EmployeeID, FirstName, LastName, BirthDate, HireDate, Status, DepartmentID, RoleID) VALUES\n"
        + ",\n".join(emp_vals)
        + ";\n"
    )

    # 6. EMPLOYEETRAINING (600 unique (CourseID, EmployeeID) pairs)
    et_vals = []
    for i in range(600):
        cid = (i % 500) + 1
        eid = 2001 + (i % 600)
        cdate = rand_date(2020, 2025)
        grade = round(random.uniform(70, 100), 2)
        et_vals.append(f"({cid}, {eid}, '{cdate}', {grade})")
    lines.append(
        "INSERT IGNORE INTO EMPLOYEETRAINING (CourseID, EmployeeID, CompletionDate, Grade) VALUES\n"
        + ",\n".join(et_vals)
        + ";\n"
    )

    # 7. PAYROLL (22,000 rows) -> Table #1 with >= 20,000 rows
    # Unique (PayrollID, EmployeeID) using pid 1..22000 and eid = 2001 + (pid % 800)
    pay_vals = []
    for pid in range(1, 22001):
        eid = 2001 + (pid % 800)
        month = (pid % 12) + 1
        year = 2024 + ((pid // 12) % 2)
        p_start = date(year, month, 1)
        # Safe end-of-month day (1..28)
        p_end = date(year, month, 28)
        gross = round(random.uniform(11000, 32000), 2)
        bonus = round(random.uniform(0, 3500), 2)
        net = round(gross + bonus - random.uniform(1200, 5500), 2)
        pay_vals.append(f"({pid}, {eid}, '{p_start}', '{p_end}', {gross}, {net}, {bonus})")
    lines.append(
        "INSERT IGNORE INTO PAYROLL (PayrollID, EmployeeID, PayPeriodStart, PayPeriodEnd, GrossSalary, NetSalary, Bonus) VALUES\n"
        + ",\n".join(pay_vals)
        + ";\n"
    )

    # 8. EMPLOYEESHIFT (22,000 rows) -> Table #2 with >= 20,000 rows
    # 1,100 shifts (1..1100) x 20 distinct employees per shift = 22,000 unique (ShiftID, EmployeeID) pairs
    att_statuses = ["Present", "Present", "Present", "Late", "Absent"]
    es_vals = []
    for sid in range(1, 1101):
        start_offset = (sid * 20) % 800
        for k in range(20):
            eid = 2001 + ((start_offset + k) % 800)
            att = random.choice(att_statuses)
            es_vals.append(f"({sid}, {eid}, '{att}')")
    lines.append(
        "INSERT IGNORE INTO EMPLOYEESHIFT (ShiftID, EmployeeID, AttendanceStatus) VALUES\n"
        + ",\n".join(es_vals)
        + ";\n"
    )

    lines.append("SET FOREIGN_KEY_CHECKS = 1;")
    with open(OUT_FILE, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(f"Generated {OUT_FILE} successfully.")

if __name__ == "__main__":
    main()