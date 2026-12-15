--Create a view which displays the borrowing information (id, stname, stsurname and the total number of borrowings) for each
--student.
create view borrow_info as
select stid, stname, stsurname, count(*) "Number of Borrowings"
from students
join borrowing
    on(stuid = stid)
group by stid, stname, stsurname;

select * from borrow_info;
--Creating Procedures & Functions
set serveroutput on;
--Q1. Write a procedure which calculates and updates the punishment payments for all students. If the student
--returned the book back later than the due date there will be a punishment payment. Daily punishment payment
--is 2.25 TL.
--The procedure displays the number of records that have been updated. Call the procedure using a program block.
--Updated version of the table
--(You may check the content of the borrowing table from sqldeveloper)
select * from borrowing;
update borrowing
set punishment = punishment + (2.25 * (returndate - duedate))
where returndate > duedate;
create or replace procedure punishment_calc is
begin
    update borrowing
    set punishment = (returndate - duedate) * 2.25
    where returndate > duedate;
    
    dbms_output.put_line(sql%rowcount || ' records have been updated.');
end;
/

begin
    punishment_calc;
    
    dbms_output.put_line('punishment calculation done :)');
end;
/
select * from borrowing;
--Q2. Write a procedure that displays the avaliable book list.
create or replace procedure list_available is
    begin
        dbms_output.put_line('List of Available Books');
        for rec in (
        select isbn, title, status
        from books
        where status = 'A'
        ) loop
        dbms_output.put_line(rec.isbn || ' ' || rec.title || ' ' || rec.status);
        end loop;
        
    end;
/

create or replace procedure display_books is
    cursor book_cur is
        select isbn, title, status from books where status = 'A';
    rec book_cur%rowtype;
begin
    dbms_output.put_line('List of Available Books');
    open book_cur;
    loop
        fetch book_cur into rec;
        exit when book_cur%notfound;
        dbms_output.put_line(rec.isbn || ' ' || rec.title || ' ' || rec.status);
    end loop;
    close book_cur;
end;
/

begin
    display_books;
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
--Updated version of the tables
--(Borrowdate: 01-DEC-26, You may check the content of the books and borrowing tables from sqldeveloper)
select * from books;
desc books;
select * from borrowing;
create or replace procedure reservation(p_isbn in varchar2, p_stid in number) is
    p_status books.status%type;
begin
    select status into p_status from books where isbn = p_isbn;
    if p_status = 'A' then
        insert into borrowing
        values(p_stid, p_isbn, sysdate, null, sysdate + 15, 0);
        update books
        set status = 'N'
        where isbn = p_isbn;
        dbms_output.put_line('The Book ' || p_isbn || ' borrowed');
    else
        dbms_output.put_line('SORRY! The book is NOt available');
    end if;
end;
/

    accept b_isbn char prompt 'Enter the ISBN of the book:'
    accept s_id number prompt 'Enter the Student Id:'

begin
    reservation('&b_isbn', &s_id);
    commit;
end;
/

select * from borrowing;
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
create or replace function punishment_levels return number is
    p_red_count number := 0;
    v_level varchar2(10);
begin
    for rec in (select s.stid, s.stname, s.stsurname, sum(b.punishment) as total_pun
                from students s join borrowing b on (s.stid = b.stuid)
                group by s.stid, s.stname, s.stsurname) loop
        case
            when rec.total_pun > 10 then
                v_level := 'Red';
                p_red_count := p_red_count + 1;
            when rec.total_pun >= 1 then
                v_level := 'Yellow';
            else
                v_level := 'Green';
        end case;
        
        dbms_output.put_line(rec.stid || ' ' || rec.stname || ' ' || rec.stsurname || ': ' || v_level || ' Level user with the punishment payment ' || rec.total_pun || ' TL');
    end loop;
    
    return p_red_count;
end;
/

declare
    v_red number;
begin
    v_red := punishment_levels;
    dbms_output.put_line(chr(10) || 'Total number of Red Level Users: ' || v_red);
end;
/