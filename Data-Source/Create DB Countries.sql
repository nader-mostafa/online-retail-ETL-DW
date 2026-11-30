CREATE DATABASE OnlineRetailSource;

SELECT count(*) FROM Countries_Source;

SELECT COUNT(DISTINCT Country) FROM Countries_Source;
SELECT * FROM Countries_Source WHERE Country IS NULL OR Country = '';


-- Ba3ml import file l sheet excel
