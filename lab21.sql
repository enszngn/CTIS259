select * from borrowing;
--Creating VIEW
--Create a view which displays the borrowing information (id, stname, stsurname and the total number of borrowings) for each
--student.
create or replace view borrowinginfo as
select stid, stname, stsurname, count(bisbn) "number of borrowings"
from students join borrowing
    on(stuid = stid)
group by stid, stname, stsurname
order by stid asc;
select * from borrowinginfo;

--Creating Procedures & Functions
--Q1. Write a procedure which calculates and updates the punishment payments for all students. If the student
--returned the book back later than the due date there will be a punishment payment. Daily punishment payment
--is 2.25 TL.
--The procedure displays the number of records that have been updated. Call the procedure using a program block.
set serveroutput on;
create or replace procedure calculatepunishment
is
begin
    update borrowing
    set punishment = (returndate - duedate) * 2.25
    where returndate > duedate;
    dbms_output.put_line(sql%rowcount || ' records have been updated!');
    dbms_output.put_line('punishment calculation done :)');
end;
/

begin
    calculatepunishment;
end;
/

select * from borrowing;

--Q2. Write a procedure that displays the avaliable book list.

create or replace procedure displaybooks
is
    cursor book_cur is
    select isbn, title, status
    from books
    where status = 'A';
begin
    dbms_output.put_line('List of Available Books');
    for book_rec in book_cur loop
        dbms_output.put_line(book_rec.isbn || ' ' || book_rec.title || ' ' || book_rec.status);
    end loop;
end;
/

begin
    displaybooks;
end;
/

--Q3. Write a procedure that makes a reservation for a book. The procedure takes the book isbn and the student
--id as input parameters and makes the reservation if the book is available, otherwise displays a warning message
--like “SORRY! The book is NOT available”.
-- Each borrowed book should be returned in 15 days. So, add the 15 days to system date and use it as due
--date.
-- Insert a new record into the borrowing table.
-- The borrowed book’s status should also be updated to ‘N’ in the Books table.
-- Display the appropriate messages for the user inputs using “accept command”.

desc books;
accept bookisbn char prompt 'Enter the ISBN of the book:';
accept studentid number prompt 'Enter the Student Id';

create or replace procedure reservation(bookisbn books.isbn%type, studentid  students.stid%type)
is
begin
    update books
    set status = 'N'
    where isbn = bookisbn and status = 'A';
    if sql%rowcount = 0 then
        dbms_output.put_line('SORRY! the book is NOT available.');
    else
        insert into borrowing
        values(studentid, bookisbn, sysdate, null, sysdate + 15, 0);
        dbms_output.put_line('The book ' || bookisbn || ' borrowed');
    end if;
end;
/

select * from books;

begin
    reservation('&bookisbn', &studentid);
end;
/

select * from books;
commit;
--Q4. Write a function which finds the punishment level of each student according to their total punishment payments. The
--function displays the id, name, surname, punishment level and the total punishment payment for all students.
--The punishment level criteria is as follows;
--Punishment Level
--Total punishment
--payment (TL)
--Red >10
--Yellow 1 - 10
--Green 0
--The function counts and returns the number of red level users.

create or replace function punishmentlevel return number
is
    cursor punish_cur is
    select stid, stname, stsurname, sum(punishment) totalpunishment
    from students join borrowing
        on(stid = stuid)
    group by stid, stname, stsurname;
    level varchar2(10);
    redcounter number := 0;
begin
    for punish_rec in punish_cur loop
        case 
            when punish_rec.totalpunishment = 0 then level := 'Green';
            when punish_rec.totalpunishment <= 10 then level := 'Yellow';
            when punish_rec.totalpunishment > 10 then level := 'Red'; 
                 redcounter := redcounter + 1;
        end case;
        dbms_output.put_line(punish_rec.stid || ' ' || punish_rec.stname || ' ' || punish_rec.stsurname || ': ' || level || ' Level user with the punishment payment  ' || punish_rec.totalpunishment || ' TL');
    end loop;
    return redcounter;
end;
/

declare
    redcounter number;
begin
    redcounter := punishmentlevel;
    dbms_output.put_line('Total number of Red Level Users: ' || redcounter);
end;
/