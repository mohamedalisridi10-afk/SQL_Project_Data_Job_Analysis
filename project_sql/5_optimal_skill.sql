WITH skills_demand AS (
    SELECT 
        skills_dim.skills,
        skills_dim.skill_id,
        COUNT(job_postings_fact.job_id) AS demand_count
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE job_title_short = 'Data Analyst'
        AND job_work_from_home = true
        AND salary_year_avg IS NOT NULL
    GROUP BY
        skills_dim.skill_id,
        skills_dim.skills  -- ← Ajouter skills ici
),
avg_salary AS (
    SELECT 
        skills_dim.skill_id,
        ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE job_title_short = 'Data Analyst'
        AND job_postings_fact.salary_year_avg IS NOT NULL
        AND job_work_from_home = true
    GROUP BY 
        skills_dim.skill_id  -- ← Ou skills_job_dim.skill_id, les deux fonctionnent
)
SELECT 
    skills_demand.skill_id,
    skills_demand.skills,
    demand_count,
    salary
FROM skills_demand
INNER JOIN avg_salary ON skills_demand.skill_id = avg_salary.skill_id  -- ← Changé 'salary' en 'avg_salary'
WHERE skills_demand.demand_count > 10 
ORDER BY salary DESC,
         demand_count DESC
LIMIT 25;
-------------
SELECT 
    s.skill_id,
    s.skills,
    COUNT(*) AS demand_count,
    ROUND(AVG(j.salary_year_avg), 0) AS salary
FROM job_postings_fact j
INNER JOIN skills_job_dim sj ON j.job_id = sj.job_id
INNER JOIN skills_dim s ON sj.skill_id = s.skill_id
WHERE j.job_title_short = 'Data Analyst'
    AND j.job_work_from_home = true
    AND j.salary_year_avg IS NOT NULL
GROUP BY s.skill_id, s.skills
HAVING COUNT(*) > 10
ORDER BY salary DESC, demand_count DESC
LIMIT 25;