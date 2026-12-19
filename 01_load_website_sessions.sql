/* Step 1 of 4 | Load website_sessions into SQL Server (database: practice_db)
   Edit the path to where your original website_sessions.csv is saved. */
USE practice_db;
DROP TABLE IF EXISTS stg_sessions;

CREATE TABLE stg_sessions (
    website_session_id VARCHAR(20), created_at VARCHAR(30), user_id VARCHAR(20), is_repeat_session VARCHAR(5),
    utm_source VARCHAR(100), utm_campaign VARCHAR(100), utm_content VARCHAR(100),
    device_type VARCHAR(50), http_referer VARCHAR(500));

BULK INSERT stg_sessions FROM 'C:\Users\USER\Desktop\AnalystLab Week2\website_sessions.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', KEEPNULLS, CODEPAGE='65001');

SET DATEFORMAT mdy;
DROP TABLE IF EXISTS website_sessions;
CREATE TABLE website_sessions (
    website_session_id INT NOT NULL PRIMARY KEY, created_at DATETIME NOT NULL, user_id INT NOT NULL,
    is_repeat_session TINYINT NOT NULL, utm_source VARCHAR(50) NULL, utm_campaign VARCHAR(50) NULL,
    utm_content VARCHAR(50) NULL, device_type VARCHAR(20) NOT NULL, http_referer VARCHAR(200) NULL);

INSERT website_sessions
SELECT CAST(website_session_id AS INT), TRY_CONVERT(DATETIME, created_at, 101), CAST(user_id AS INT), CAST(is_repeat_session AS TINYINT),
       NULLIF(LTRIM(RTRIM(utm_source)),''), NULLIF(LTRIM(RTRIM(utm_campaign)),''), NULLIF(LTRIM(RTRIM(utm_content)),''),
       device_type, NULLIF(LTRIM(RTRIM(http_referer)),'')
FROM stg_sessions;
DROP TABLE stg_sessions;

/* CLEANING STEP: the source file stores blanks as the literal text 'NULL'. Convert them to real NULLs. */
UPDATE website_sessions SET
    utm_source   = NULLIF(utm_source,'NULL'),
    utm_campaign = NULLIF(utm_campaign,'NULL'),
    utm_content  = NULLIF(utm_content,'NULL'),
    http_referer = NULLIF(http_referer,'NULL');

-- CHECK: expect 472871 | 83328 | 39917
SELECT COUNT(*) AS sessions,
       SUM(CASE WHEN utm_source IS NULL THEN 1 ELSE 0 END) AS null_source,
       SUM(CASE WHEN http_referer IS NULL THEN 1 ELSE 0 END) AS null_referer
FROM website_sessions;
