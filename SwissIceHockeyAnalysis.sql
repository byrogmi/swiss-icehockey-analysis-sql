-- ============================================================================
-- SWISS ICE HOCKEY MATCH DATA ANALYSIS
-- Description: Analysis of Swiss Ice Hockey match results using string manipulation, 
--              conditional aggregation, subqueries, and season pattern matching.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: DATA CLEANING & MATCH-LEVEL HIGHLIGHTS
-- ----------------------------------------------------------------------------

-- 1.1 Highest Scoring Matches Overall (Top 10)
SELECT
    amc.Datum AS Date,
    amc.Home AS Hometeam,
    amc.Away AS Awayteam,
    amc.Resultat AS Result,
    CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) + 
    CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED) AS Total_Goals
FROM Swiss_IceHockey.`All-Matchs.csv` amc
WHERE amc.Resultat LIKE '%:%' AND amc.Resultat NOT LIKE '%-%'
ORDER BY Total_Goals DESC
LIMIT 10;

-- 1.2 Matches with Largest Goal Difference (Blowout Wins Top 10)
SELECT
    amc.Datum AS Date,
    amc.Home AS Hometeam,
    amc.Away AS Awayteam,
    amc.Resultat AS Result,
    ABS(
        CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) - 
        CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED)
    ) AS Goal_Difference
FROM Swiss_IceHockey.`All-Matchs.csv` amc
WHERE amc.Resultat LIKE '%:%' AND amc.Resultat NOT LIKE '%-%'
ORDER BY Goal_Difference DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- SECTION 2: ADVANCED STRING PARSING (PERIOD-BY-PERIOD ANALYSIS)
-- ----------------------------------------------------------------------------

-- 2.1 Highest Scoring 2nd Period (Top 10)
SELECT
    amc.Home AS Hometeam,
    amc.Away AS Awayteam,
    amc.Resultat AS Result,
    amc.Drittel AS Period,
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(SUBSTRING_INDEX(amc.Drittel, '|', 2), '|', -1), ':', 1) AS SIGNED) +
    CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(SUBSTRING_INDEX(amc.Drittel, '|', 2), '|', -1), ':', -1) AS SIGNED) 
    AS Goals_2nd_Period
FROM Swiss_IceHockey.`All-Matchs.csv` amc
WHERE amc.Drittel LIKE '%|%|%'
ORDER BY Goals_2nd_Period DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- SECTION 3: TEAM PERFORMANCE & CONDITIONAL AGGREGATION (Case Statement)
-- ----------------------------------------------------------------------------

-- 3.1 Home Win Percentage & Shutout Rate per Team (All Teams)
SELECT
    amc.Home AS Team,
    COUNT(*) AS Total_Homegames,  
    -- Home Wins
    SUM(CASE 
        WHEN CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) > 
             CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED) 
        THEN 1 ELSE 0 
    END) AS Homewins,   
    -- Home Shutouts
    COUNT(CASE WHEN amc.Resultat LIKE '%:0' THEN 1 END) AS Home_Shutouts,
    -- Shutout Rate in %
    ROUND(
        COUNT(CASE WHEN amc.Resultat LIKE '%:0' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS Shutout_Rate
FROM Swiss_IceHockey.`All-Matchs.csv` amc
WHERE amc.Resultat LIKE '%:%' AND amc.Resultat NOT LIKE '%-%'
GROUP BY amc.Home
ORDER BY Homewins DESC;


-- ----------------------------------------------------------------------------
-- SECTION 4: SEASON-OVER-SEASON COMPARISON 
-- ----------------------------------------------------------------------------

-- 4.1 Goal Averages per Season: Regular Season vs. Playoffs
SELECT
    CASE 
        WHEN MONTH(amc.Datum) >= 9 THEN CONCAT(YEAR(amc.Datum), '/', YEAR(amc.Datum) + 1)
        ELSE CONCAT(YEAR(amc.Datum) - 1, '/', YEAR(amc.Datum))
    END AS Season,  
    COUNT(*) AS Number_of_Games,  
    SUM(
        CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) + 
        CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED)
    ) AS Total_Goals,   
    ROUND(AVG(CASE 
        WHEN amc.Phase = 'Regular Season' 
        THEN CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) + CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED) 
    END), 2) AS AVG_Goals_RegularSeason,  
    ROUND(AVG(CASE 
        WHEN amc.Phase LIKE '%Playoff%' 
        THEN CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) + CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED) 
    END), 2) AS AVG_Goals_Playoffs
FROM Swiss_IceHockey.`All-Matchs.csv` amc
WHERE amc.Resultat LIKE '%:%' AND amc.Resultat NOT LIKE '%-%'
GROUP BY Season
ORDER BY Season ASC;


-- ----------------------------------------------------------------------------
-- SECTION 5: POST SEASON PARTICIPATION 
-- ----------------------------------------------------------------------------

-- 5.1 Total Playoff & Playout Appearances per Team (Home + Away Combined)
SELECT
    Team,
    SUM(CASE WHEN Phase LIKE '%Playoff%' THEN 1 ELSE 0 END) AS Playoff_Games,
    SUM(CASE WHEN Phase LIKE '%Playout%' THEN 1 ELSE 0 END) AS Playout_Games,  
    COUNT(*) AS Total_Postseason_Games
FROM (
    SELECT amc.Home AS Team, amc.Phase FROM Swiss_IceHockey.`All-Matchs.csv` amc
    UNION ALL
    SELECT amc.Away AS Team, amc.Phase FROM Swiss_IceHockey.`All-Matchs.csv` amc
) AS All_Games
WHERE Phase LIKE '%Playoff%' OR Phase LIKE '%Playout%'
GROUP BY Team
ORDER BY Playoff_Games DESC;


-- 5.2 League Champions per Year (Playoff Final Winner)
SELECT 
    YEAR(amc.Datum) AS Season,
    amc.Home AS Hometeam,
    amc.Away AS Awayteam,
    amc.Resultat AS Result,
    CASE 
        WHEN CAST(SUBSTRING_INDEX(amc.Resultat, ':', 1) AS SIGNED) > 
             CAST(SUBSTRING_INDEX(amc.Resultat, ':', -1) AS SIGNED) 
        THEN amc.Home
        ELSE amc.Away
    END AS Champion
FROM Swiss_IceHockey.`All-Matchs.csv` amc
WHERE amc.Phase = 'Playoff Final'
  AND amc.Datum IN (
      SELECT MAX(sub.Datum)
      FROM Swiss_IceHockey.`All-Matchs.csv` sub
      WHERE sub.Phase = 'Playoff Final'
      GROUP BY YEAR(sub.Datum)
  )
ORDER BY Season ASC;