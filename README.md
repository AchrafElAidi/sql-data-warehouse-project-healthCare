# 🏥 Clinic Data Warehouse and Analytics Project

Welcome to my **Clinic Data Warehouse and Analytics Project**!

This project demonstrates an end-to-end data warehousing and analytics solution for a healthcare clinic, built using **Microsoft SQL Server**. It covers building a data warehouse, integrating data from three source systems, cleaning heavily messy data, tracking historical changes, and generating meaningful business insights through SQL analytics.

The project is part of my journey toward becoming a **Data Engineer**. It is a step up from my first warehouse project: more sources, much dirtier data, and history tracking.

---

## 📌 Project Overview

This project is divided into two main parts:

### 1. Data Warehouse Development (Data Engineering)

**Objective:**

Build a modern data warehouse using SQL Server to consolidate clinical, billing, and HR data from multiple source systems and create a reliable foundation for analytical reporting.

**Requirements:**

- **Data Sources:** Import data from three source systems, provided as CSV files:
  - **EHR** (clinical system): patients and appointments
  - **Billing** (finance system): invoices and insurers
  - **HR**: doctors and departments
- **Data Quality:** Clean and resolve a wide range of data quality issues (inconsistent keys, mixed date and money formats, duplicates, orphan records, invalid values) before loading the data into the warehouse.
- **Data Integration:** Combine data from all three sources into a unified star schema with two fact tables sharing conformed dimensions.
- **History Tracking (SCD Type 2):** Keep the history of patient changes (city, insurer) and doctor changes (department), so each fact is linked to the dimension version that was valid at the time of the event.
- **Documentation:** Provide clear documentation of the data model and of the data quality rules to support business stakeholders and analytics teams.

### 2. BI: Analytics & Reporting (Data Analytics)

**Objective:**

Develop SQL-based analytical queries to generate insights into key business areas:

- **Patient Behavior:** Understand visit patterns, follow-ups, and no-show behavior.
- **Doctor and Department Performance:** Analyze workload, completed appointments, and cancellations.
- **Revenue and Billing:** Track revenue trends, insurer performance, rejection rates, and unpaid amounts.
- **Point-in-Time Analysis:** Answer "what was true at the time" questions, such as revenue by the patient's city at the time of the visit rather than today.

These insights help clinic management understand business performance and make data-driven decisions.

---

## 🧱 Architecture

The project follows the **Medallion Architecture**:

| Layer | Purpose |
|---|---|
| **Bronze** | Raw data loaded as-is from the CSV files. Nothing is rejected or changed. |
| **Silver** | Cleaned, typed, de-duplicated, and standardized data. Bad records are flagged. |
| **Gold** | Business-ready star schema (dimensions and facts) used for reporting and analytics. |

---

## 🛠️ Technologies & Tools

- **Microsoft SQL Server** – Database management and data warehousing.
- **SQL** – Data transformation, cleansing, and analytics.
- **Python** – Generating the synthetic messy dataset.
- **CSV Files** – Source data.
- **Git & GitHub** – Version control and project documentation.

---

## 📂 Project Structure

```
clinic-dw/
├── datasets/
│   ├── source_ehr/          # patients.csv, appointments.csv
│   ├── source_billing/      # invoices.csv, insurers.csv
│   └── source_hr/           # doctors.csv, departments.csv
├── scripts/
│   ├── init_database.sql
│   ├── bronze/              # raw tables and load procedure
│   ├── silver/              # cleaning logic and typed tables
│   └── gold/                # dimensions and facts
├── tests/                   # data quality checks
├── analysis/                # analytical SQL queries
└── docs/                    # data model and data quality rules
```

---

## ⚠️ About the Data

All data is **synthetic**: no real patient information is used. The dataset was generated on purpose with realistic problems, including:

- The same patient ID written in several formats
- Multiple date formats mixed in one column, plus impossible dates
- Money values in different formats and currencies
- Inconsistent spellings of gender, city, and status values
- Exact and conflicting duplicate records
- Orphan references (appointments pointing to missing patients or doctors)

---

## 📜 License

This project is licensed under the [MIT License](LICENSE). You are free to use, modify, and distribute this project with proper attribution.

---

## 👨‍💻 About Me

Hi! I'm **Achraf El Aidi**, an aspiring **Data Engineer** passionate about working with data and building practical solutions.

I'm currently developing my skills in data engineering, SQL, and database management through self-learning and hands-on projects.

I created this repository to document my learning journey, apply what I learn to real-world scenarios, and continuously improve my technical skills.

**My goal:** Become a skilled Data Engineer and build efficient, reliable, and scalable data solutions.

Thanks for visiting my repository! ⭐
