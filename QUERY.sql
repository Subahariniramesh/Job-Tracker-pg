

-- Level 1 – JOIN operations

-- Q1. Display the candidate name, email, job title and application date for every candidate who has applied for a job.
select c.candidate_name, c.email, j.job_title, a.application_date
from candidates c
inner join applications a
on c.candidate_id = a.candidate_id
inner join jobs j
on a.job_id = j.job_id;



-- Q2. Display each job title along with its company name, department name and recruiter name.
select j.job_title, c.company_name, d.department_name,r.recruiter_name
from jobs j
inner join departments d
on d.department_id = j.department_id
inner join companies c
on d.company_id = c.company_id
inner join recruiters r
on r.recruiter_id = j.recruiter_id;

-- Q3. Display all candidates who have applied for jobs in Chennai, along with their applied job titles and application statuses.
select c.candidate_name, j.job_title, a.application_status
from candidates c
inner join applications a
on c.candidate_id=a.candidate_id
inner join jobs j
on a.job_id=j.job_id
where j.location='Chennai'

-- Q4. Display candidate names, job titles and interview dates for candidates whose interview result is Passed.
select c.candidate_name,j.job_title,i.interview_date
from candidates c
inner join applications a
on c.candidate_id=a.candidate_id
inner join jobs j
on j.job_id=a.job_id
inner join interviews i
on i.application_id=a.application_id
where i.interview_result='Passed'

-- Q5. Display candidate names, job titles, offered salaries and offer statuses for all candidates who received job offers.
select c.candidate_name,j.job_title,o.offered_salary,o.offer_status
from candidates c
inner join applications a
on a.candidate_id=c.candidate_id
inner join jobs j
on a.job_id=j.job_id
inner join job_offers o
on a.application_id=o.application_id

-- Q6. Display each company name and the total number of jobs posted by that company, including companies that have not posted any jobs.
select c.company_name, count(j.job_id) as total_job
from companies c
left join departments d
on c.company_id=d.company_id
left join jobs j
on j.department_id=d.department_id
group by c.company_id, c.company_name

-- Level 2 – Multiple JOINs and conditions
-- Q7. Find candidates who have applied for more than one job and display their names, the number of jobs applied for and their application details.
select c.candidate_name,temp.job_applied,j.job_title,a.application_status
from candidates c
inner join applications a
on c.candidate_id=a.candidate_id
inner join jobs j
on j.job_id=a.job_id
inner join(
	select candidate_id,
	count(job_id) as job_applied
	from applications
	group by candidate_id
	having count(*)>1 order by candidate_id asc
)temp on c.candidate_id=temp.candidate_id

-- Q8. Display candidates who have both Python and SQL skills, regardless of their proficiency level.
select
    c.candidate_name,
    s.skill_name,
    cs.proficiency_level
from candidates c
inner join candidate_skills cs
    on c.candidate_id = cs.candidate_id
inner join skills s
    ON cs.skill_id = s.skill_id
where s.skill_name in ('Python', 'MySQL')

-- Q9. Find candidates who applied for jobs requiring less experience than or equal to their actual experience.
select
    c.candidate_id,
    c.candidate_name,
    c.experience_years,
    j.experience_required
from candidates c
inner join applications a
    on a.candidate_id = c.candidate_id
inner join jobs j
    on j.job_id = a.job_id
where c.experience_years >= j.experience_required;

-- Q10. Display recruiters who have posted jobs in more than one department, along with the departments they work with.
select
    r.recruiter_name,
    d.department_name,
    count(j.job_id) as total_jobs
from recruiters r
inner join jobs j
    on r.recruiter_id = j.recruiter_id
inner join departments d
    on j.department_id = d.department_id
group by
    r.recruiter_id,
    r.recruiter_name,
    d.department_id,
    d.department_name
order by r.recruiter_id;


-- Q11. Find candidates who have received an offer but have not yet accepted it. Display their names, job titles and offer details.
SELECT c.candidate_name,
       j.job_title,
       jo.offer_id,
       jo.offered_salary,
       jo.offer_date,
       jo.joining_date,
       jo.offer_status
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
JOIN jobs j
ON a.job_id = j.job_id
JOIN job_offers jo
ON a.application_id = jo.application_id
WHERE jo.offer_status = 'Pending';


-- Q12. Find candidates who have applied for every job available in a particular department.
SELECT c.candidate_id,
       c.candidate_name
FROM candidates c
WHERE NOT EXISTS (
    SELECT j.job_id
    FROM jobs j
    WHERE j.department_id = 1
    AND NOT EXISTS (
        SELECT 1
        FROM applications a
        WHERE a.candidate_id = c.candidate_id
        AND a.job_id = j.job_id
    )
);


-- Q13. Find candidates who have applied for more than 2 jobs. Display their names and total applications.
SELECT c.candidate_id,
       c.candidate_name,
       COUNT(a.application_id) AS total_applications
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
GROUP BY c.candidate_id, c.candidate_name
HAVING COUNT(a.application_id) > 2;

-- Q14. Find the highest-paid job in each department. Display the department name, job title and maximum salary.
SELECT department_name,
       job_title,
       salary_max
FROM (
    SELECT d.department_name,
           j.job_title,
           j.salary_max,
           RANK() OVER (
               PARTITION BY d.department_id
               ORDER BY j.salary_max DESC
           ) AS rnk
    FROM departments d
    JOIN jobs j
    ON d.department_id = j.department_id
) x
WHERE rnk = 1;


-- Q15. Find jobs whose application deadline has passed but whose status is still Open.
SELECT job_id,
       job_title,
       application_deadline,
       job_status
FROM jobs
WHERE application_deadline < CURRENT_DATE
AND job_status = 'Open';


-- Q16. Display each candidate's latest job application with the job title and application date.
SELECT candidate_id,
       candidate_name,
       job_title,
       application_date
FROM (
    SELECT c.candidate_id,
           c.candidate_name,
           j.job_title,
           a.application_date,
           ROW_NUMBER() OVER (
               PARTITION BY c.candidate_id
               ORDER BY a.application_date DESC
           ) AS rn
    FROM candidates c
    JOIN applications a
    ON c.candidate_id = a.candidate_id
    JOIN jobs j
    ON a.job_id = j.job_id
) x
WHERE rn = 1;


-- Q17. Rank jobs based on the total number of applications received.
SELECT j.job_id,
       j.job_title,
       COUNT(a.application_id) AS total_applications,
       RANK() OVER (
           ORDER BY COUNT(a.application_id) DESC
       ) AS job_rank
FROM jobs j
LEFT JOIN applications a
ON j.job_id = a.job_id
GROUP BY j.job_id, j.job_title;


-- Q18. Find the top three candidates based on the number of interviews attended.
SELECT c.candidate_id,
       c.candidate_name,
       COUNT(i.interview_id) AS total_interviews,
       DENSE_RANK() OVER (
           ORDER BY COUNT(i.interview_id) DESC
       ) AS candidate_rank
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
JOIN interviews i
ON a.application_id = i.application_id
GROUP BY c.candidate_id, c.candidate_name
ORDER BY total_interviews DESC
LIMIT 3;


-- Q19. Display the previous and current application status for each candidate's application.
SELECT application_id,
       candidate_id,
       application_status AS current_status,
       LAG(application_status) OVER (
           PARTITION BY candidate_id
           ORDER BY application_date
       ) AS previous_status,
       application_date
FROM applications;

-- Q20. Display the running total of applications received day by day.
SELECT application_date,
       COUNT(application_id) AS daily_applications,
       SUM(COUNT(application_id)) OVER (
           ORDER BY application_date
       ) AS running_total
FROM applications
GROUP BY application_date
ORDER BY application_date;


-- Q21. Find candidates who have applied for jobs but have never attended an interview.
SELECT DISTINCT c.candidate_id,
       c.candidate_name
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
WHERE NOT EXISTS (
    SELECT 1
    FROM interviews i
    WHERE i.application_id = a.application_id
);


-- Q22. Find candidates who have attended all scheduled interview rounds for an application.
SELECT c.candidate_id,
       c.candidate_name,
       a.application_id
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
WHERE NOT EXISTS (
    SELECT 1
    FROM interviews i
    WHERE i.application_id = a.application_id
    AND i.interview_result = 'Scheduled'
);



-- Q33. Find candidates who possess at least 3 different skills. Display their names and total skills.
SELECT c.candidate_id,
       c.candidate_name,
       COUNT(DISTINCT cs.skill_id) AS total_skills
FROM candidates c
JOIN candidate_skills cs
ON c.candidate_id = cs.candidate_id
GROUP BY c.candidate_id, c.candidate_name
HAVING COUNT(DISTINCT cs.skill_id) >= 3;


-- Q24. Display all offers that have been accepted or rejected, along with candidate names and job titles.
SELECT c.candidate_name,
       j.job_title,
       jo.offer_id,
       jo.offered_salary,
       jo.offer_status
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
JOIN jobs j
ON a.job_id = j.job_id
JOIN job_offers jo
ON a.application_id = jo.application_id
WHERE jo.offer_status IN ('Accepted', 'Rejected');


-- Q25. Find companies that have recruited candidates for every department.
SELECT c.company_id,
       c.company_name
FROM companies c
WHERE NOT EXISTS (
    SELECT d.department_id
    FROM departments d
    WHERE d.company_id = c.company_id
    AND NOT EXISTS (
        SELECT 1
        FROM jobs j
        JOIN applications a
        ON j.job_id = a.job_id
        JOIN job_offers jo
        ON a.application_id = jo.application_id
        WHERE j.department_id = d.department_id
        AND jo.offer_status = 'Accepted'
    )
);


-- Q26. Categorize job vacancies into salary bands based on their minimum and maximum salary.
SELECT job_id,
       job_title,
       salary_min,
       salary_max,
       CASE
           WHEN salary_max < 30000 THEN 'Low Salary'
           WHEN salary_max BETWEEN 30000 AND 60000 THEN 'Medium Salary'
           WHEN salary_max BETWEEN 60001 AND 100000 THEN 'High Salary'
           ELSE 'Premium Salary'
       END AS salary_category
FROM jobs;


-- Q27. Calculate the percentage of applications shortlisted for each job.
SELECT j.job_id,
       j.job_title,
       COUNT(a.application_id) AS total_applications,
       COUNT(
           CASE
               WHEN a.application_status = 'Shortlisted'
               THEN 1
           END
       ) AS shortlisted_count,
       ROUND(
           COUNT(
               CASE
                   WHEN a.application_status = 'Shortlisted'
                   THEN 1
               END
           ) * 100.0 /
           NULLIF(COUNT(a.application_id), 0),
           2
       ) AS shortlisted_percentage
FROM jobs j
LEFT JOIN applications a
ON j.job_id = a.job_id
GROUP BY j.job_id, j.job_title;


-- Q28. Find candidates who have applied for jobs across multiple departments.
SELECT c.candidate_id,
       c.candidate_name,
       COUNT(DISTINCT j.department_id) AS total_departments
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
JOIN jobs j
ON a.job_id = j.job_id
GROUP BY c.candidate_id, c.candidate_name
HAVING COUNT(DISTINCT j.department_id) > 1;


-- Q29. Calculate the application-to-offer conversion rate for each company.
SELECT c.company_id,
       c.company_name,
       COUNT(DISTINCT a.application_id) AS total_applications,
       COUNT(DISTINCT jo.application_id) AS total_offers,
       ROUND(
           COUNT(DISTINCT jo.application_id) * 100.0 /
           NULLIF(COUNT(DISTINCT a.application_id), 0),
           2
       ) AS conversion_percentage
FROM companies c
JOIN departments d
ON c.company_id = d.company_id
JOIN jobs j
ON d.department_id = j.department_id
LEFT JOIN applications a
ON j.job_id = a.job_id
LEFT JOIN job_offers jo
ON a.application_id = jo.application_id
GROUP BY c.company_id, c.company_name;


-- Q30. Find candidates who applied for jobs requiring skills they do not possess.
SELECT DISTINCT c.candidate_id,
       c.candidate_name,
       j.job_id,
       j.job_title,
       s.skill_name
FROM candidates c
JOIN applications a
ON c.candidate_id = a.candidate_id
JOIN jobs j
ON a.job_id = j.job_id
JOIN skills s
ON j.job_description ILIKE '%' || s.skill_name || '%'
WHERE NOT EXISTS (
    SELECT 1
    FROM candidate_skills cs
    WHERE cs.candidate_id = c.candidate_id
    AND cs.skill_id = s.skill_id
);