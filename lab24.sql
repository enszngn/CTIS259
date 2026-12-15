--Creating View
--Create a view that displays the number of appointments of each doctor along with the doctor id, doctor name and
--specialty. 
create view doctorinfo as
select d.doctorid, dname, specialty, count(appointmentid) numberofappointments
from doctors d join appointments a
    on(d.doctorid = a.doctorid)
group by d.doctorid, dname, specialty;

select * from doctorinfo;

--Creating Procedures & Functions
--Create the specified procedures or functions and write the anonymous PL/SQL blocks to execute them.

--Q1. Patient Medical History Report Procedure
--Write a procedure that takes a patient Id as input parameter and displays all medical records for the 
--patient. If there is no medical report for the patient, an appropriate message will be displayed.
--Write an anonymous block to read the patient id from the user and test your procedure.
--“An explicit cursor does not raise the NO_DATA_FOUND exception. The NO_DATA_FOUND exception is raised only in
--specific contexts, such as when a SELECT INTO statement returns no rows, but not during a fetch operation from an explicit
--cursor”
set serveroutput on;
select * from medicalrecords;
create or replace procedure displaypatient 
(pid in number)
is
    cursor mycursor is
        select * from medicalrecords
        where patientid = pid;
    rec mycursor%rowtype;
begin
    open mycursor;
    loop
        fetch mycursor into rec;
        exit when mycursor%notfound;
        dbms_output.put_line('Diagnosis: ' || rec.diagnosis || ', Treatment: ' || rec.treatment || ', Record Date: ' || to_char(rec.recorddate, 'yyyy-mm-dd'));
    end loop;
    if mycursor%rowcount = 0 then
        dbms_output.put_line('The patient does not exist or does not have any medical record.');
    end if;
    close mycursor;
end;
/

begin
    displaypatient(&EnterPatientID);
end;
/

--Q2. Doctor Schedule
--Write a function that takes the doctor id as input parameter, retrieves all appointments for 
--the given doctor. The function counts and returns the number of appointments of the doctor.
--Write anonymous block, read the doctor id from the user and test the function. If there is no appointment, 
--then display a warning.
select * from appointments;
create or replace function displaydoctor (docid number) return number
is
    cursor mycursor is
        select * 
        from appointments a join patients p
            on(a.patientid = p.patientid)
        where docid = doctorid;
    rec mycursor%rowtype;
    numofappointments number := 0;
begin
    open mycursor;
    loop
        fetch mycursor into rec;
        exit when mycursor%notfound;
        dbms_output.put_line('Appointment Date: ' || to_char(rec.appointmentdate, 'yyyy-mm-dd') || ', Patient Name: ' || rec.pname || ', Status: ' || rec.status);
        numofappointments := numofappointments + 1;
        end loop;
    if mycursor%rowcount = 0 then
        dbms_output.put_line('The doctor does not exist or does not have any appointments.');
    end if;
    return numofappointments;
end;
/

declare
    numofappointments number;
begin
    numofappointments := displaydoctor(&EnterDoctorID);
    dbms_output.put_line('Total Appointments: ' || numofappointments);
end;
/

--Q3. Doctor Appointments Report Procedure
--Write a procedure that displays the information of all doctors (Doctor Name and the Number of appointments)
--with their appointments’ details (Appointment date, appointment time and patient name).
--If no appointments exist, a warning message will be displayed. 
--Write an anonymous block to test your procedure.
select * from appointments;
select * from patients;

create or replace procedure doctorappointments
is
    cursor doccur is
        select dname, d.doctorid, count(appointmentid) appointmentcount
        from doctors d left outer join appointments a
            on(d.doctorid = a.doctorid)
        group by dname, d.doctorid;
    docrec doccur%rowtype;
    cursor appcursor(docid number) is
        select * from appointments a join patients p
            on(a.patientid = p.patientid)
        where doctorid = docid
        order by appointmentdate asc;
    apprec appcursor%rowtype;
begin
    open doccur;
    loop
        fetch doccur into docrec;
        exit when doccur%notfound;
        dbms_output.put_line('Doctor: ' || docrec.dname);
        dbms_output.put_line('Number of Appointments: ' || docrec.appointmentcount);
        dbms_output.put_line('***********************');
        open appcursor(docrec.doctorid);
        loop
            fetch appcursor into apprec;
            exit when appcursor%notfound;
            dbms_output.put_line('Appointment Info: ' || to_char(apprec.appointmentdate, 'yyyy-mm-dd') || ' @' || apprec.appointmenttime || ', ' || apprec.pname);
        end loop;
        close appcursor;
        dbms_output.put_line('-----------------------');
    end loop;
    close doccur;
end;
/

begin
    doctorappointments;
end;
/
