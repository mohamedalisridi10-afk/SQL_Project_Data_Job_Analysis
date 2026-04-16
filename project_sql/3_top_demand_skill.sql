select 
    skills,
    count(job_postings_fact.job_id) as num_jobs
from job_postings_fact
INNER JOIN skills_job_dim on job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim on skills_job_dim.skill_id = skills_dim.skill_id
WHERE job_title_short = 'Data Analyst'
AND job_work_from_home = true
group by
    skills
order by 
    num_jobs desc
LIMIT 5