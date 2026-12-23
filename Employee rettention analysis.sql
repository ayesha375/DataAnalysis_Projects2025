USE employee_retention;

ALTER TABLE employee_performance_retention_1000
CHANGE `ï»¿EmployeeID` EmployeeID INT;

USE employee_retention;

ALTER TABLE hr_employee_retention_dataset
CHANGE `ï»¿EmployeeID` EmployeeID INT;

SELECT * FROM employee_retention.employee_performance_retention_1000;


SELECT * FROM employee_retention.hr_employee_retention_dataset;

# Which employee segments have the highest attrition risk?
SELECT
    Department,
    JobLevel,
    PromotionEligible,

    CASE
        WHEN Salary < 50000 THEN 'Low Salary'
        WHEN Salary < 100000 THEN 'Medium Salary'
        ELSE 'High Salary'
    END AS Salary_Band,

    CASE
        WHEN EngagementScore < 60 THEN 'Low Engagement'
        WHEN EngagementScore < 80 THEN 'Medium Engagement'
        ELSE 'High Engagement'
    END AS Engagement_Level,

    COUNT(*) AS Employee_Count,

    SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS Attrition_Count,

    ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate

FROM employee_retention.employee_performance_retention_1000

GROUP BY
    Department,
    JobLevel,
    PromotionEligible,
    CASE
        WHEN Salary < 50000 THEN 'Low Salary'
        WHEN Salary < 100000 THEN 'Medium Salary'
        ELSE 'High Salary'
    END,
    CASE
        WHEN EngagementScore < 60 THEN 'Low Engagement'
        WHEN EngagementScore < 80 THEN 'Medium Engagement'
        ELSE 'High Engagement'
    END

HAVING COUNT(*) >= 10

ORDER BY Attrition_Rate DESC;

# Which departments have high attrition among low-salary and low-engagement employees?
SELECT
    Department,
COUNT(*) AS high_risk_employees,
SUM(CASE
    WHEN Attrition = 'YES' THEN 1
    ELSE 0
END) AS Attrition_Count,

ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate
    
FROM employee_retention.employee_performance_retention_1000
WHERE Salary < 50000
  AND EngagementScore < 60

GROUP BY Department

ORDER BY Attrition_Rate DESC;

# 3.Which departments have high attrition among low-engagement employees?
SELECT
     Department,
     COUNT(*) AS low_engagement_employees,
     
SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS Attrition_Count,

    ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate
    
FROM employee_retention.employee_performance_retention_1000
WHERE EngagementScore < 60

GROUP BY Department

ORDER BY Attrition_Rate DESC;
     
# 4.Does attrition differ between employees who are and aren't eligible for promotion?
SELECT
   PromotionEligible,
   COUNT(*) AS Total_Employees,
SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS Attrition_Count,

    ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate

FROM employee_retention.employee_performance_retention_1000

GROUP BY PromotionEligible
ORDER BY Attrition_Rate DESC;

# 5.How many employees with low engagement have left?
SELECT
    CASE
        WHEN EngagementScore < 60 THEN 'Low Engagement'
        WHEN EngagementScore < 80 THEN 'Medium Engagement'
        ELSE 'High Engagement'
    END AS Engagement_Level,

    COUNT(*) AS Total_Employees,

    SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS Attrition_Count,

    ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate

FROM employee_retention.employee_performance_retention_1000

GROUP BY
    CASE
        WHEN EngagementScore < 60 THEN 'Low Engagement'
        WHEN EngagementScore < 80 THEN 'Medium Engagement'
        ELSE 'High Engagement'
    END

ORDER BY Attrition_Rate DESC;

# 6.Which job level has the highest attrition?
SELECT
    Department,
    JobLevel,
    COUNT(*) AS Total_Employees,

    SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS Attrition_Count,

    ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate

FROM employee_retention.employee_performance_retention_1000

GROUP BY Department,
         JobLevel
         
ORDER BY Attrition_Rate DESC;      

# 7.How many employees in each salary band have left?
SELECT
    CASE
        WHEN Salary < 50000 THEN 'Low Salary'
        WHEN Salary < 100000 THEN 'Medium Salary'
        ELSE 'High Salary'
    END AS Salary_Band,

    COUNT(*) AS Total_Employees,

    SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS Attrition_Count,

    ROUND(
        100.0 * SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Attrition_Rate

FROM employee_retention.employee_performance_retention_1000

GROUP BY
    CASE
        WHEN Salary < 50000 THEN 'Low Salary'
        WHEN Salary < 100000 THEN 'Medium Salary'
        ELSE 'High Salary'
    END

ORDER BY Attrition_Rate DESC;

# 8.Which departments have attrition above the company average?
WITH DepartmentAttrition AS (
    SELECT
        Department,
        100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*) AS Attrition_Rate
    FROM employee_retention.employee_performance_retention_1000
    GROUP BY Department
),
CompanyAttrition AS (
    SELECT
        100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*) AS Overall_Rate
    FROM employee_retention.employee_performance_retention_1000
)
SELECT
    d.Department,
    ROUND(d.Attrition_Rate, 2) AS Attrition_Rate,
    ROUND(c.Overall_Rate, 2) AS Company_Attrition_Rate
FROM DepartmentAttrition d
CROSS JOIN CompanyAttrition c
WHERE d.Attrition_Rate > c.Overall_Rate;

WITH DepartmentAttrition AS (
    SELECT
        Department,
        COUNT(*) AS Total_Employees,
        SUM(
            CASE
                WHEN Attrition = 'Yes' THEN 1
                ELSE 0
            END
        ) AS Attrition_Count,
        100.0 * SUM(
            CASE
                WHEN Attrition = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*) AS Attrition_Rate
    FROM employee_retention.employee_performance_retention_1000
    GROUP BY Department
),

# 8.Which departments have an attrition rate higher than the overall organization attrition rate?
CompanyAttrition AS (
    SELECT
        100.0 * SUM(
            CASE
                WHEN Attrition = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*) AS Overall_Attrition_Rate
    FROM employee_retention.employee_performance_retention_1000
)

SELECT
    d.Department,
    d.Total_Employees,
    d.Attrition_Count,
    ROUND(d.Attrition_Rate, 2) AS Attrition_Rate,
    ROUND(c.Overall_Attrition_Rate, 2) AS Overall_Attrition_Rate,
    ROUND(
        d.Attrition_Rate - c.Overall_Attrition_Rate,
        2
    ) AS Difference_From_Overall
FROM DepartmentAttrition d
CROSS JOIN CompanyAttrition c
WHERE d.Attrition_Rate > c.Overall_Attrition_Rate
ORDER BY d.Attrition_Rate DESC;

#9.What percentage of employees leave from each department?
SELECT
    Department,

    COUNT(*) AS Total_Employees,

    SUM(
        CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Attrition_Count,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN Attrition = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS Attrition_Rate

FROM employee_retention.employee_performance_retention_1000

GROUP BY Department

ORDER BY Attrition_Rate DESC;
     
 # 10.How many employees have left from each department? 
SELECT
     Department,
     COUNT(*) AS Attrition_Count
from  employee_retention.employee_performance_retention_1000
WHERE  Attrition = 'YES'
GROUP BY Department
ORDER BY Attrition_Count DESC; 
 
 # 11.How many employees have left the company?
 SELECT COUNT(*) AS Attriton_count
 from employee_retention.employee_performance_retention_1000
 WHERE Attrition = 'YES';
      
# 12.Which combination of Education + Job Level has the highest attrition?
 SELECT
      e.EmployeeID,
      e.Education,
      e.Attrition,
      p.JobLevel
from employee_retention.hr_employee_retention_dataset AS e
INNER JOIN employee_retention.employee_performance_retention_1000 AS p
          ON e.EmployeeID = p.EmployeeID;
          
 # 13.alterDoes education level affect employee attrition?     
 SELECT
    e.Education,
    p.JobLevel,

    COUNT(*) AS Employee_Count,

    SUM(
        CASE
            WHEN e.Attrition = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Attrition_Count,

    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN e.Attrition = 'Yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS Attrition_Rate

FROM employee_retention.hr_employee_retention_dataset AS e

INNER JOIN employee_retention.employee_performance_retention_1000 AS p
    ON e.EmployeeID = p.EmployeeID

GROUP BY
    e.Education,
    p.JobLevel

ORDER BY
    Attrition_Rate DESC

LIMIT 20;
      
 
# 14.Who are the top 10 employees based on performance? 
 SELECT
      e.EmployeeID,
      e.Department,
      e.JobRole,
      p.Salary,
      p.ManagerRating,
      p.EngagementScore,
      e.PerformanceRating
from employee_retention.hr_employee_retention_dataset AS e
INNER JOIN employee_retention.employee_performance_retention_1000 AS p
      ON e.EmployeeID = p.EmployeeID
ORDER BY       
      p.ManagerRating DESC,
       p.EngagementScore DESC
LIMIT 10;    

# 15.Does remote work improve employee engagement? 
SELECT
     p.RemoteWork,
     COUNT(*) AS Employees,
     ROUND(AVG(p.EngagementScore),2) AS Avg_Engagement
FROM employee_retention.hr_employee_retention_dataset AS e    
INNER JOIN employee_retention.employee_performance_retention_1000 AS p
    ON e.EmployeeID = p.EmployeeID
GROUP BY p.RemoteWork; 