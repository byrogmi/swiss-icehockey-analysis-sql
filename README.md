# Swiss Ice Hockey Data Analysis (SQL)
---

### Project Overview
In this repository i analysed the Swiss Ice Hockey Match Data (National League) from 2009 - 2023. In this project i did data extractions, cleaning and aggregations in MySQL to get insight about team performance, period-by-period goal distributions, season trends and playoff participation. 

### Key SQL concepts illustrated with examples
* **String Parsing & Text Extraction:** Processing period-by-period scores (e.g., `3:2|1:0|2:1`) using nested `SUBSTRING_INDEX` and `CAST`.
* **Conditional Aggregation:** Utilizing `SUM(CASE WHEN ...)` and `COUNT(CASE WHEN ...)` to compute win rates, shutouts, and regular season vs. playoff goal averages.
* **Custom Date & Season Logic:** Handling cross-calendar sports seasons (September–May) dynamically using `CASE WHEN MONTH(...) >= 9`.
* **Subqueries & Set Operations:** Unifying home and away match records with `UNION ALL` and isolating playoff final champions using correlated subqueries.

### Script Structure
1. **Section 1: Data Cleaning & Match Highlights** — High-scoring games and maximum goal differences.
2. **Section 2: Advanced String Parsing** — Period-by-period goal extraction.
3. **Section 3: Team Performance & Conditional Aggregation** — Home win percentages and shutout rates.
4. **Section 4: Season-Over-Season Comparison** — Year-over-year goal averages (Regular Season vs. Playoffs).
5. **Section 5: Postseason Participation** — Total playoff/playout games combined and championship history.

### Screenshots & Visual Insights of two sample Queries
Below are **only two** sample queries and execution results from my Script, you'll find **more** if you download the File and open it.  

### Team Performance & Shutout Rates 

<img src="https://github.com/user-attachments/assets/9dc0981c-1039-4133-b030-67394f63ce86" width="600" alt="Team Performance" /> 

### Goal Average per Season: Regular Season vs. Playoffs 

<img src="https://github.com/user-attachments/assets/e0eb06f7-7dc9-47ce-8725-051133dbf6f9" width="884" height="657" alt="5 GoalAVGPerSeason"/> 

### About me and this Project
This project forms part of my portfolio and my journey towards becoming a data analyst. Having successfully completed a data analysis bootcamp, I am currently working independently to expand my portfolio with projects I have created myself.
