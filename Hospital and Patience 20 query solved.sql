Create Table hospital_patients
(

	patients_id serial primary key,
	patient_name varchar(20),
	gender varchar(20),
	age int,
	city varchar(20),
	insurance_type varchar (20)

);



Create Table hospital_visits
(

	visit_id serial primary key,
	patient_id int,
	department varchar(20),
	doctor_name varchar(20),
	admission_date date,
	discharge_date date,
	treatment_cost numeric(10,2),
	status varchar(20)
);


select * from hospital_patients;

select * from hospital_visits;



--1. Show all patients from London

select * from hospital_patients
where city = 'London';


--2. Count total patients

select count(*)
from hospital_patients;



--3. List all hospital departments

select distinct department
from hospital_visits;



--4. Show patients who are currently admitted


select * from hospital_visits
where status = 'Admitted';



--5. Average treatment cost

select avg(treatment_cost) as average_cost
from hospital_visits;



--6. Patients without insurance

select * from hospital_patients
where insurance_type = 'None';



--7. Total treatment cost per department


select department, sum(treatment_cost)as total_cost_per_department
from hospital_visits
group by department;



--8. Number of visits per patient

SELECT patient_id, COUNT(*) AS visit_count
FROM hospital_visits
GROUP BY patient_id;



--9. Patient details with their treatment cost

select * from hospital_patients;

select * from hospital_visits;

select p.patient_name, v.treatment_cost
from hospital_patients p
join
hospital_visits v
On p.patients_id = v.patient_id;




--10. Top 5 most expensive treatments

select * from hospital_visits
order by treatment_cost desc
limit 5;



--11. Average treatment cost by insurance type


select p.insurance_type, avg(v.treatment_cost) as average_cost
from hospital_patients p
join
hospital_visits v
on p.patients_id = v.patient_id
group by p.insurance_type;



--12. Patients treated in Cardiology

select distinct p.patient_name, v.department
from hospital_patients p
join
hospital_visits v
on p.patients_id = v.patient_id
where v.department = 'Cardiology';



--13. Length of hospital stay per visit

select visit_id,
		discharge_date - admission_date as stay_length
		from hospital_visits;


--14. Patients with treatment cost above average

SELECT *
FROM hospital_visits
WHERE treatment_cost >
(
    SELECT AVG(treatment_cost)
    FROM hospital_visits
);





--15. Rank patients by total spending

select
	patient_id,
	sum(treatment_cost) as total_cost,
	Rank() over (order by sum(treatment_cost)DESC) as rank_patients
	from hospital_visits
	group by patient_id;




--16. Department-wise revenue percentage

select department,
Round(
	sum(treatment_cost) * 100.0 /
	sum(sum(treatment_cost)) over (), 2
) as revenue_percentage
from hospital_visits
group by department;


--17. Most expensive patient per department

SELECT *
FROM (
    SELECT
        department,
        patient_id,
        SUM(treatment_cost) AS total_cost,
        RANK() OVER (PARTITION BY department ORDER BY SUM(treatment_cost) DESC) AS rnk
    FROM hospital_visits
    GROUP BY department, patient_id
) ranked
WHERE rnk = 1;



--18. Detect unusually expensive treatments

SELECT *
FROM hospital_visits
WHERE treatment_cost >
(
    SELECT AVG(treatment_cost) + 3 * STDDEV(treatment_cost)
    FROM hospital_visits
);


--19. Patients visiting multiple departments

SELECT patient_id
FROM hospital_visits
GROUP BY patient_id
HAVING COUNT(DISTINCT department) > 1;


--20. Create a dashboard-ready materialized view


CREATE MATERIALIZED VIEW hospital_summary AS
SELECT
    department,
    COUNT(*) AS total_visits,
    SUM(treatment_cost) AS total_revenue,
    AVG(treatment_cost) AS avg_cost
FROM hospital_visits
GROUP BY department;