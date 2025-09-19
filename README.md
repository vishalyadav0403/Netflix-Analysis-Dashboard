# Netflix-Analysis-Dashboard
Tableau Dashboard for Netflix Content Analysis (2008–2021), with data cleaned and transformed in PostgreSQL.

# 🎬 Netflix Content Analysis Dashboard

This project analyzes Netflix content (2008–2021) using **PostgreSQL** for data cleaning and **Tableau** for visualization.  
It explores patterns in content types, release trends, directors, and regional contributions.

---

## 📊 Dashboard Preview
![Netflix Dashboard](Annotation%202025-09-19%20184811.png)

---

## 🔗 Interactive Dashboard
👉 [View on Tableau Public](https://public.tableau.com/views/NetflixContentDashboard20082021/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

---

## 📂 Files in this Repository
- `Netflix.sql` → PostgreSQL script to clean and transform the raw dataset  
- `Annotation 2025-09-19 184811.png` → Dashboard screenshot  
- *(Optional: Add `Netflix_Dashboard.twbx` if you want to share your Tableau workbook)*  

---

## 🛠️ Process
1. **Data Cleaning in PostgreSQL**  
   - Created staging & cleaned tables  
   - Standardized missing values (e.g., unknown directors/countries)  
   - Extracted `duration_value` and `duration_unit`  
   - Normalized genres into a separate table and mapping table  
   - Created a `VIEW` for shows with flattened genre lists  

2. **Exploratory SQL Queries**  
   - Top genres  
   - Movies vs. TV Shows per country  
   - Directors with the most titles & average durations  
   - Monthly trends of new content added  
   - Genre overlap (Drama + Thriller)  
   - Countries with longest average movie durations  
   - TV shows with the most genre diversity  

3. **Visualization in Tableau**  
   - **Top 10 Countries by Content**  
   - **Content Added Over Time**  
   - **Movies vs TV Show Breakdown**  
   - **Average Duration by Rating**  
   - **Top Directors**  
   - **Releases by Year**  

---

## 📌 Insights
- The **United States** dominates Netflix content.  
- **2018** saw the highest number of content releases.  
- Movies are generally longer than TV shows, with some countries averaging >100 minutes.  
- Certain directors like **Rajiv Chilaka** and **Raúl Campos** appear frequently.  
- Genres like **Drama** and **Comedy** are the most common.  

---

## 🚀 How to Run
1. Run the SQL script (`Netflix.sql`) in **PostgreSQL**.  
2. Connect Tableau to the cleaned database (`netflix_data` & `netflix_with_genres`).  
3. Import the `.twbx` workbook (if shared) or replicate visuals using the provided queries.  

---

👤 **Created by:** Vishal Yadav  
📅 **Data Range:** 2008–2021  
📌 **Tools Used:** PostgreSQL, Tableau, SQL  

---
