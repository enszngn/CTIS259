--Insert data into the MY_EMPLOYEE table.
--1. Run the statement in the lab_10_01.sql script to build the MY_EMPLOYEE table used in this
--practice.
--2. Describe the structure of the MY_EMPLOYEE table to identify the column names.
desc my_employee;
--3. Create an INSERT statement to add the first row of data to the MY_EMPLOYEE table from the
--following sample data. Do not list the columns in the INSERT clause. Do not enter all rows yet.
insert into my_employee
values (1, 'Patel', 'Ralph', 'rpatel', 895);
--4. Populate the MY_EMPLOYEE table with the second row of the sample data from the preceding list.
--This time, list the columns explicitly in the INSERT clause.
insert into my_employee (id, last_name, first_name, userid, salary)
values (2, 'Dance', 'Betty', 'bdance', 860);
--5. Confirm your addition to the table.
select * from my_employee;
--6. Write an INSERT statement in a dynamic reusable script file to load the remaining rows into the
--MY_EMPLOYEE table. The script should prompt for all the columns (ID, LAST_NAME, FIRST_NAME,
--USERID, and SALARY). Save this script to a lab_10_06.sql file.
insert into my_employee
values (&Enter_id, '&Enter_name', '&Enter_lastname', '&Enter_userid', &Enter_salary);
rollback;
--7. Populate the table with the next two rows of the sample data listed in step 3 by running the INSERT
--statement in the script that you created.
insert into my_employee
values (3, 'Biri', 'Ben', 'bbiri', 1100);
insert into my_employee
values (4, 'Newman', 'Chad', 'cnewman', 750);
--8. Confirm your additions to the table.
select * from my_employee;
--9. Make the data additions permanent.
commit;
--Update and delete data in the MY_EMPLOYEE table.
--10. Change the last name of employee 3 to Drexler.
update my_employee
set last_name = 'Drexler'
where id = 3;
--11. Change the salary to $1,000 for all employees who have a salary less than $900.
update my_employee
set salary = 1000
where salary < 900;
--12. Verify your changes to the table.
select * from my_employee;
--13. Delete Betty Dancs from the MY_EMPLOYEE table.
delete my_employee
where last_name = 'Dance' and first_name = 'Betty';
--14. Confirm your changes to the table.
select * from my_employee;
--15. Commit all pending changes.
commit;
--Control data transaction to the MY_EMPLOYEE table.
--16. Populate the table with the last row of the sample data listed in step 3 by using the statements in the
--script that you created in step 6. Run the statements in the script.
--17. Confirm your addition to the table.
select * from my_employee;
--18. Mark an intermediate point in the processing of the transaction.
savepoint enes;
--19. Delete all the rows from the MY_EMPLOYEE table.
delete my_employee;
--20. Confirm that the table is empty.
select * from my_employee;
--21. Discard the most recent DELETE operation without discarding the earlier INSERT operation.
rollback to savepoint enes;
--22. Confirm that the new row is still intact.
select * from my_employee;
--23. Make the data addition permanent.
commit;
--24. Modify the lab_10_06.sql script such that the USERID is generated automatically by
--concatenating the first letter of the first name and the first seven characters of the last name. The
--generated USERID must be in lowercase. Therefore, the script should not prompt for the USERID. Save
--this script to a file named lab_10_24.sql.
insert into my_employee
values (&Enter_id, '&&Enter_name', '&&Enter_lastname', concat(substr(lower('&enter_name'), 1, 1), substr(lower('&enter_lastname'), 1, 7)), &Enter_salary);
select * from my_employee;
undefine Enter_name;
undefine Enter_lastname;
--25. Run the lab_10_24.sql script to insert the following record:
--26. Confirm that the new row was added with correct USERID.
select * from my_employee;
--Practice 12-1: Creating Other Schema Objects
--Part 1
--1. The staff in the HR department wants to hide some of the data in the EMPLOYEES table.
--Create a view called EMPLOYEES_VU based on the employee numbers, employee last names, and
--department numbers from the EMPLOYEES table. The heading for the employee name should be
--EMPLOYEE.
create view employees_vuu as
select employee_id, last_name EMPLOYEE, department_id
from employees;
--2. Confirm that the view works. Display the contents of the EMPLOYEES_VU view.
select * from employees_vuu;
--3. Using your EMPLOYEES_VU view, write a query for the HR department to display all employee names
--and department numbers.
select employee, department_id
from employees_vuu;
--4. Create a view called locations_view based on the department number, department name with
--their location information (location_id and city) from the DEPARTMENTS and LOCATIONS table. Display
--the contents of the view locations_view.
create view locations_view as
select department_id, department_name, location_id, city
from departments;
--Part 2
--If you didn’t create the table “dept” in the previous labs, create the table as follows;
--7. You need a sequence that can be used with the PRIMARY KEY column of the DEPT table. The
--sequence should start at 200 and have a maximum value of 1,000. Have your sequence increment by
--10. Name the sequence DEPT_ID_SEQ.
create sequence dept_id_seq
start with 200
maxvalue 1000
increment by 10;
--8. To test your sequence, write a script to insert two rows in the DEPT table. Name your script
--lab_12_08.sql. Be sure to use the sequence that you created for the ID column. Add two
--departments: Education and Administration. Confirm your additions. Run the commands in your script.
insert into dept
values (dept_id_seq.nextval, 'Education');

insert into dept
values (dept_id_seq.nextval, 'Administration');
select * from dept;
