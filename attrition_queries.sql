create database project
use project
#Step 0:
SELECT COUNT(*) FROM employee_data;

## step1:ATTRITION RATE
SELECT COUNT(*) AS total_employees, SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_percent
FROM employee_data;

## step2: which department has the highest and lowest attrition rate
SELECT Department, COUNT(*) AS total_employees, SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate
FROM employee_data
GROUP BY Department;

## step3: salary Analysis
SELECT CASE WHEN MonthlyIncome < 3000 THEN 'Low Salary' WHEN MonthlyIncome BETWEEN 3000 AND 7000 THEN 'Medium Salary'
ELSE 'High Salary' END AS salary_group, COUNT(*) AS total_employees, SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate
FROM employee_data
GROUP BY salary_group
ORDER BY attrition_rate DESC;

## STEP 4 — OVERTIME ANALYSIS
SELECT OverTime, COUNT(*) AS total_employees, SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate
FROM employee_data
GROUP BY OverTime;

## step 5:Understand how experience (tenure) affects attrition
SELECT CASE WHEN YearsAtCompany <= 2 THEN '0-2 Years'WHEN YearsAtCompany BETWEEN 3 AND 5 THEN '3-5 Years'
ELSE '6+ Years' END AS experience_group,COUNT(*) AS total_employees,SUM(CASE WHEN Attrition = 'Yes' THEN 1 
ELSE 0 END) AS employees_left,ROUND(SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
2) AS attrition_rate
FROM employee_data
GROUP BY experience_group
ORDER BY attrition_rate DESC;

##STEP 6.0 — RISK SCORING SYSTEM
SELECT EmployeeNumber,Department,JobRole,(CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END + CASE WHEN MonthlyIncome < 3000 THEN 1 ELSE 0 END +
CASE WHEN YearsAtCompany <= 2 THEN 1 ELSE 0 END) AS risk_score
FROM employee_data;
## step 6.1 RISK CATEGORY CREATION
SELECT *,CASE WHEN risk_score = 3 THEN 'High Risk'WHEN risk_score = 2 THEN 'Medium Risk'
ELSE 'Low Risk'END AS risk_category FROM (SELECT EmployeeNumber,Department,JobRole,
(CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END +CASE WHEN MonthlyIncome < 3000 THEN 1 ELSE 0 END +
CASE WHEN YearsAtCompany <= 2 THEN 1 ELSE 0 END) AS risk_score
FROM employee_data) t;

##STEP 7 — DEPARTMENT RISK INDEX
SELECT Department,AVG(risk_score) AS avg_risk_score FROM (SELECT Department,
(CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END +CASE WHEN MonthlyIncome < 3000 THEN 1 ELSE 0 END +CASE WHEN YearsAtCompany <= 2 THEN 1 ELSE 0 END
) AS risk_score FROM employee_data) t
GROUP BY Department
ORDER BY avg_risk_score DESC;

## step8: Create FINAL TABLE / VIEW
CREATE VIEW employee_risk_view AS
SELECT EmployeeNumber,Department,JobRole,MonthlyIncome,OverTime,YearsAtCompany,
(CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END +CASE WHEN MonthlyIncome < 3000 THEN 1 ELSE 0 END +
CASE WHEN YearsAtCompany <= 2 THEN 1 ELSE 0 END) AS risk_score,CASE 
WHEN (CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END +CASE WHEN MonthlyIncome < 3000 THEN 1 ELSE 0 END +
CASE WHEN YearsAtCompany <= 2 THEN 1 ELSE 0 END) = 3 THEN 'High Risk'
WHEN (CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END +CASE WHEN MonthlyIncome < 3000 THEN 1 ELSE 0 END +
CASE WHEN YearsAtCompany <= 2 THEN 1 ELSE 0 END) = 2 THEN 'Medium Risk'
ELSE 'Low Risk'END AS risk_category
FROM employee_data;
SELECT * FROM employee_risk_view 