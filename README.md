# 🍽️ Mess Management System (Oracle SQL Project)

## 📘 Project Overview
The **Mess Management System** is a relational database project designed using **Oracle SQL** to manage students, mess memberships, meal transactions, and staff records efficiently.  
The database follows **3rd Normal Form (3NF)** and includes the use of **constraints, triggers, functions, procedures, and sequences** for automation and data consistency.

---

## 🧱 Database Design
### Key Tables
1. **Student** – Stores student details (name, branch, semester, etc.)
2. **Mess_Membership** – Tracks student memberships, validity dates, and fees.
3. **Meal_Transaction** – Logs meals consumed, meal types, and total amounts.
4. **Mess_Staff** – Maintains information about mess staff and salaries.

All tables are normalized up to **3NF**, eliminating redundancy and ensuring data integrity.

---

## ⚙️ Features Implemented
| Feature | Description |
|----------|-------------|
| **Normalization (1NF–3NF)** | Properly structured and related tables |
| **Primary & Foreign Keys** | Relationships among tables using key constraints |
| **Sequences** | Auto-generating unique IDs |
| **Triggers** | <ul><li>Auto-generate Student IDs</li><li>Validate membership dates</li><li>Auto-calculate total meal amount</li></ul> |
| **Functions** | <ul><li>Calculate total monthly mess fees</li><li>Get student’s meal consumption per month</li></ul> |
| **Stored Procedure** | Generate a formatted **Monthly Mess Report** using cursor and DBMS_OUTPUT |
| **Data Integrity** | Includes `CHECK`, `NOT NULL`, and `UNIQUE` constraints |

---

## 🧮 Example Functionalities
### 🧩 Automatic ID Generation
Uses Oracle **sequences** and a **trigger** to assign student IDs automatically on insertion.

### ⚠️ Validation Trigger
Prevents invalid membership periods where the end date is before the start date.

### 💰 Meal Cost Calculation
Trigger auto-calculates total cost based on meal type and meals consumed.

### 📊 Monthly Mess Report
Generates a report of total meals and amount spent per student using a stored procedure.

---

## 🧠 Technologies Used
- **Oracle SQL / PL-SQL**
- **Triggers, Functions, Procedures**
- **Sequences & Constraints**
- **Normalization (1NF to 3NF)**

---

## 📥 How to Run
1. Copy the SQL script into [Oracle Live SQL](https://livesql.oracle.com/).
2. Execute the entire script sequentially to create tables, sequences, and triggers.
3. Insert sample data.
4. Run:
   ```sql
   EXEC generate_monthly_report(10, 2025);
