--1. Group functions work across many rows to produce one result per group.
--True/False
-- True
--2. Group functions include nulls in calculations.
--True/False
-- False
--3. The WHERE clause restricts rows before inclusion in a group calculation.
--True/False
-- True
--The HR department needs the following reports:
--4. Find the highest, lowest, sum, and average salary of all employees. Label the columns Maximum,
--Minimum, Sum, and Average, respectively. Round your results to the nearest whole number. Save
--your SQL statement as lab_06_04.sql. Run the query.
select max(salary) Maximum, min(salary) Minimum, sum(salary) Sum, avg(salary) Average
from employees;
--5. Modify the query in lab_06_04.sql to display the minimum, maximum, sum, and average
--salary for each job type. Save lab_06_04.sql as lab_06_05.sql again. Run the
--statement in lab_06_05.sql.
select job_id, max(salary) Maximum, min(salary) Minimum, sum(salary) Sum, round(avg(salary)) Average
from employees
group by job_id;
--6. Write a query to display the number of people with the same job.
select job_id, count(employee_id)
from employees
group by job_id;
--Generalize the query so that the user in the HR department is prompted for a job title. Save the script to
--a file named lab_06_06.sql. Run the query. Enter IT_PROG when prompted.
select job_id, count(*)
from employees
where job_id = '&jobid'
group by job_id;
--7. Determine the number of managers without listing them. Label the column Number of
--Managers.
--Hint: Use the MANAGER_ID column to determine the number of managers.
select count(distinct manager_id) "Number of Managers"
from employees;
--8. Find the difference between the highest and lowest salaries. Label the column DIFFERENCE.
select max(salary) - min(salary) DIFFERENCE
from employees;
--9. Create a report to display the manager number and the salary of the lowest-paid employee for that
--manager. Exclude anyone whose manager is not known. Exclude any groups where the minimum
--salary is $6,000 or less. Sort the output in descending order of salary.
select manager_id, min(salary)
from employees
where manager_id is not null
group by manager_id
having min(salary) > 6000
order by min(salary) desc;
--10. Create a query to display the total number of employees and, of that total, the number of
--employees hired in 1995, 1996, 1997, and 1998. Create appropriate column headings.
select * from employees;
select count(*) total, count(case when hire_date like '%95%' then 1 end) "1995",
                count(case when hire_date like '%96%' then 1 end) "1996",
                count(case when hire_date like '%97%' then 1 end) "1997",
                count(case when hire_date like '%98%' then 1 end) "1998"
from employees;
--11. Create a matrix query to display the job, the salary for that job based on department number, and
--the total salary for that job, for departments 20, 50, 80, and 90, giving each column an appropriate
--heading.
select job_id JOB, sum(case department_id when 20 then salary end) "Dept 20",
                    sum(case department_id when 50 then salary end) "Dept 50",
                    sum(case department_id when 80 then salary end) "Dept 80",
                    sum(case department_id when 90 then salary end) "Dept 90",
                    sum(salary) Total
from employees
group by job_id;
--Please USE stu (fStudentId) accounts!
--If you haven’t created the Library database yet, download the LibraryDB.zip and run the provided scripts to create the
--database and insert the data into the tables. Then solve the following queries.
--QUERIES
--Q1. How many books are there for each status?
select status, count(*)
from books
group by status;
--Q2. List the number of authors from each country, starting with the country that has the most authors.
select country, count(*)
from authors
group by country
order by count(*) desc;
--Q3. For each author, display the author ID, name, surname, and number of books written, sorted by book count in
--descending order
select aid, aname, asurname, count(b.isbn)
from authors
join bookaut aut
    on (aid = auid)
join books b
    on (b.isbn = aut.isbn)
group by aid, aname, asurname
order by count(b.isbn) desc;
--Q4. Display the number of borrowings made in each month of 2024.
select count(case to_char(borrowdate, 'mm/yyyy') when '01/2024' then 1 end) "01/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '02/2024' then 1 end) "02/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '03/2024' then 1 end) "03/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '04/2024' then 1 end) "04/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '05/2024' then 1 end) "05/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '06/2024' then 1 end) "06/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '07/2024' then 1 end) "07/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '08/2024' then 1 end) "08/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '09/2024' then 1 end) "09/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '10/2024' then 1 end) "10/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '11/2024' then 1 end) "11/2024",
        count(case to_char(borrowdate, 'mm/yyyy') when '12/2024' then 1 end) "12/2024"
from borrowing;

select to_char(borrowdate, 'mm/yyyy') Month, count(*) "Book Count"
from borrowing
where to_char(borrowdate, 'yyyy') = '2024'
group by to_char(borrowdate, 'mm/yyyy');
--Q5. Display the number of borrowings for every student, including students who have never borrowed a book.
select * from students;
select stid, count(bisbn)
from students left join borrowing
    on (stid = stuid)
group by stid;
--Q6. Display the ISBN and title of each book together with the number of times it has been borrowed.Include books that
--have never been borrowed
select isbn, title, count(bisbn)
from books left outer join borrowing
    on (bisbn = isbn)
group by isbn, title;
--Q7. Show the titles of books that were borrowed more than once, together with the number of times they were
--borrowed.
select title, count(bisbn)
from books join borrowing
    on (bisbn = isbn)
group by title
having count(bisbn) > 1;
--Q8. Display the names of authors who have written at least two books.
select aname, count(isbn)
from authors
join bookaut
    on (aid = auid)
group by aname
having count(isbn) >= 2;
--Q9. Show the books that have more than one author, with the number of authors.
select title, count(aid)
from books b
join bookaut aut
    on (b.isbn = aut.isbn)
join authors
    on (aid = auid)
group by title
having count(aid) > 1;
--Q10. For each student, display the number of books returned late.Include only students with at least one late return.
select stuid, count(*)
from borrowing
where returndate > duedate or (returndate is null and sysdate > duedate)
group by stuid
having count(*) >= 1;
--Q11. List all books that were returned late, with the student name and the number of days late.
select title, stname, case when returndate is null then trunc(sysdate - duedate)
                            when returndate > duedate then returndate - duedate end late
from students
join borrowing
    on (stid = stuid)
join books
    on (isbn = bisbn)
where returndate > duedate or (returndate is null and sysdate > duedate);
--Q12. Find the average borrowing duration (in days) of each book that has been returned.Show the longest average first.
select * from borrowing;
select bisbn, avg(returndate - borrowdate)
from borrowing
where returndate is not null
group by bisbn
order by avg(returndate - borrowdate) desc;
--Q13. Display the names and surnames of students who have borrowed more than one different book.
select stname, stsurname, count(distinct bisbn)
from students
join borrowing
    on (stid = stuid)
group by stname, stsurname
having count(distinct bisbn) > 1;
--Q14. Find the authors who wrote more books than the average number of books per author.
select aname, asurname, count(b.isbn)
from authors
join bookaut aut
    on (aid = auid)
join books b
    on (b.isbn = aut.isbn)
group by aname, asurname
having count(b.isbn) > (select avg(count(isbn))
                        from bookaut
                        join authors
                            on (auid= aid)
                        group by auid);
--Q15. Find the most borrowed book or books.
select title, count(*)
from books
join borrowing
    on (isbn = bisbn)
group by title
having count(*) = (select max(count(*))
                    from borrowing
                    group by bisbn);
--Q16. For every student, show the most recently borrowed book.
select stuid, bisbn, title, borrowdate
from borrowing join books
    on (bisbn = isbn)
where (stuid, borrowdate) in (select stuid, max(borrowdate)
                                from borrowing
                                group by stuid);
                            
--Q17. Display the borrowing records (student ID, ISBN, and borrow date) made after all borrowings of student 111.
select stuid, bisbn, borrowdate
from borrowing
where borrowdate > all (select borrowdate
                        from borrowing
                        where stuid = 111);