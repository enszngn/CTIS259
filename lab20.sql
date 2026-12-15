set serveroutput on;
declare
    total_rows number(2);
begin
    update personnel
    set salary = salary + 500;
    
    if sql%notfound then
        dbms_output.put_line('There is no personnel in the list');
    elsif sql%found then
        total_rows := sql%rowcount;
        dbms_output.put_line('There are ' || total_rows || ' personnel');
        commit;
    end if;
end;
/

select * from personnel;

set serveroutput on;
declare
    cursor personnel_cur is
        select id, name, sname, salary
        from personnel;
        
    c_rec personnel_cur%rowtype;
begin
    open personnel_cur;
    loop
        fetch personnel_cur into c_rec;
        exit when personnel_cur%notfound;
        dbms_output.put_line(c_rec.id || ' ' || c_rec.name || ' ' || c_rec.sname || ' earns ' || c_rec.salary || ' $');
    end loop;
    close personnel_cur;
end;
/

create or replace procedure disp_employee(dept_id in employees.department_id%type)
is
    cursor emp_cur is
        select last_name, first_name, salary
        from employees
        where department_id = dept_id;
    emp_rec emp_cur%rowtype;
begin
    open emp_cur;
    loop
        fetch emp_cur into emp_rec;
        exit when emp_cur%notfound;
        dbms_output.put_line(emp_rec.last_name || ', ' || emp_rec.first_name || ': ' || emp_rec.salary);
    end loop;
    close emp_cur;
    end;
/

create or replace procedure emp_sal(dept_id in employees.department_id%type, raise number)
is
begin
    if sql%notfound then
        dbms_output.put_line('There are no employees in the list.');
    else
        update employees
        set salary = salary * raise
        where department_id = dept_id;
        dbms_output.put_line(sql%rowcount || ' records have been updated.');
    end if;
end;
/

accept dept_id number prompt 'Please enter department id:';
accept raise number prompt 'Please enter the salary raise amount:';

begin
    emp_sal(&dept_id, &raise);
    disp_employee(&dept_id);
end;
/