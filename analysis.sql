CREATE DATABASE IF NOT EXISTS GAME_ANALYSIS;
USE DATABASE GAME_ANALYSIS;
CREATE SCHEMA IF NOT EXISTS PUBLIC;
CREATE STAGE IF NOT EXISTS PUBLIC.my_stage
    DIRECTORY = (ENABLE = TRUE);

    USE DATABASE GAME_ANALYSIS;
USE SCHEMA PUBLIC;

CREATE OR REPLACE TABLE COOKIE_CATS (
    userid          INT,
    version         VARCHAR,
    sum_gamerounds  INT,
    retention_1     BOOLEAN,
    retention_7     BOOLEAN
);

CREATE OR REPLACE TABLE GAMING_BEHAVIOR (
    PlayerID                    INT,
    Age                         INT,
    Gender                      VARCHAR,
    Location                    VARCHAR,
    GameGenre                   VARCHAR,
    PlayTimeHours               FLOAT,
    InGamePurchases             INT,
    GameDifficulty              VARCHAR,
    SessionsPerWeek             INT,
    AvgSessionDurationMinutes   INT,
    PlayerLevel                 INT,
    AchievementsUnlocked        INT,
    EngagementLevel             VARCHAR
);

USE DATABASE GAME_ANALYSIS;
USE SCHEMA PUBLIC;

-- Load Cookie Cats data
COPY INTO COOKIE_CATS
FROM @my_stage/cookie_cats_clean.csv
FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1);

-- Load Gaming Behavior data
COPY INTO GAMING_BEHAVIOR
FROM @my_stage/online_gaming_behavior_dataset.csv
FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1);

SELECT COUNT(*) FROM COOKIE_CATS;
SELECT COUNT(*) FROM GAMING_BEHAVIOR;



SELECT
    COUNT(*)                                                    AS total_users,
    SUM(CASE WHEN RETENTION_1 = TRUE THEN 1 ELSE 0 END)        AS retained_day1,
    SUM(CASE WHEN RETENTION_7 = TRUE THEN 1 ELSE 0 END)        AS retained_day7,
    ROUND(AVG(CASE WHEN RETENTION_1 = TRUE THEN 1.0 ELSE 0 END) * 100, 2) AS day1_retention_pct,
    ROUND(AVG(CASE WHEN RETENTION_7 = TRUE THEN 1.0 ELSE 0 END) * 100, 2) AS day7_retention_pct
FROM COOKIE_CATS;


-- Query 2: Retention Rate by A/B Group
SELECT
    VERSION,
    COUNT(*)                                                             AS total_users,
    ROUND(AVG(CASE WHEN RETENTION_1 = TRUE THEN 1.0 ELSE 0 END) * 100, 2) AS day1_retention_pct,
    ROUND(AVG(CASE WHEN RETENTION_7 = TRUE THEN 1.0 ELSE 0 END) * 100, 2) AS day7_retention_pct
FROM COOKIE_CATS
GROUP BY VERSION
ORDER BY VERSION;

-- Query 3: User Segmentation by Game Rounds
SELECT
    CASE
        WHEN SUM_GAMEROUNDS <= 5  THEN 'Casual'
        WHEN SUM_GAMEROUNDS <= 50 THEN 'Mid-core'
        ELSE 'Hardcore'
    END                                                                    AS segment,
    COUNT(*)                                                               AS user_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)                   AS user_pct,
    ROUND(AVG(CASE WHEN RETENTION_1 = TRUE THEN 1.0 ELSE 0 END) * 100, 1) AS day1_retention_pct,
    ROUND(AVG(CASE WHEN RETENTION_7 = TRUE THEN 1.0 ELSE 0 END) * 100, 1) AS day7_retention_pct
FROM COOKIE_CATS
GROUP BY segment
ORDER BY user_count DESC;


-- Query 4: User Funnel Analysis
SELECT
    'All Users'                                    AS stage,
    COUNT(*)                                       AS users,
    100.0                                          AS pct_of_total
FROM GAMING_BEHAVIOR

UNION ALL

SELECT
    'Active (Sessions >= 2)'                       AS stage,
    COUNT(*)                                       AS users,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM GAMING_BEHAVIOR), 1) AS pct_of_total
FROM GAMING_BEHAVIOR
WHERE SESSIONSPERWEEK >= 2

UNION ALL

SELECT
    'Engaged (Level >= 20)'                        AS stage,
    COUNT(*)                                       AS users,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM GAMING_BEHAVIOR), 1) AS pct_of_total
FROM GAMING_BEHAVIOR
WHERE SESSIONSPERWEEK >= 2
  AND PLAYERLEVEL >= 20

UNION ALL

SELECT
    'Paying (InGamePurchases = 1)'                 AS stage,
    COUNT(*)                                       AS users,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM GAMING_BEHAVIOR), 1) AS pct_of_total
FROM GAMING_BEHAVIOR
WHERE SESSIONSPERWEEK >= 2
  AND PLAYERLEVEL >= 20
  AND INGAMEPURCHASES = 1;