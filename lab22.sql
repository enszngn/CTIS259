set serveroutput on;
declare
    cnt number(2);
begin
    select count(*) into cnt from driver;
    
    if cnt=0 then
        dbms_output.put_line('There are no drivers.');
    else
        dbms_output.put_line('There are ' || cnt || ' drivers.');
    end if;
end;
/

select * from tab;
select * from sponsors;

declare
    avg_amount number(15, 5);
    user_company varchar2(10) := '&user_company';
begin
    select avg(supported_amount) into avg_amount
    from sponsors where company = user_company;
    if avg_amount is null then
        dbms_output.put_line(user_company || ' is not among sponsors.');
    elsif avg_amount = 0 then
        dbms_output.put_line('No support is given by ' || user_company);
    elsif avg_amount = 500000 then
        dbms_output.put_line(user_company || ': Fairly Good Amount with ' || avg_amount);
    else
        dbms_output.put_line(user_company || ': Among the Top Sponsors with ' || avg_amount);
    end if;
end;
/

CREATE OR REPLACE PROCEDURE Company_Support_Amount (user_company in VARCHAR2, the_result out varchar2)
IS
    avg_amount number(15, 5);
begin
    select avg(supported_amount) into avg_amount
    from sponsors where company = user_company;
    if avg_amount is null then
        dbms_output.put_line(user_company || ' is not among sponsors.');
    elsif avg_amount = 0 then
        dbms_output.put_line('No support is given by ' || user_company);
    elsif avg_amount = 500000 then
        dbms_output.put_line(user_company || ': Fairly Good Amount with ' || avg_amount);
    else
        dbms_output.put_line(user_company || ': Among the Top Sponsors with ' || avg_amount);
    end if;
end;
/

declare
    the_output varchar2(50);
begin
    Company_Support_Amount('OYAK', the_output);
    dbms_output.put_line(the_output);
end;
/

drop procedure company_support_amount;

CREATE OR REPLACE function Company_Support_Amount (user_company in VARCHAR2) return varchar2
IS
    avg_amount number(15, 5);
begin
    select avg(supported_amount) into avg_amount
    from sponsors where company = user_company;
    if avg_amount is null then
        return user_company || ' is not among sponsors.';
    elsif avg_amount = 0 then
        return 'No support is given by ' || user_company;
    elsif avg_amount = 500000 then
        return user_company || ': Fairly Good Amount with ' || avg_amount;
    else
        return user_company || ': Among the Top Sponsors with ' || avg_amount;
    end if;
end;
/

declare
    the_output varchar2(50);
begin
    the_output := company_support_amount('OYAK');
    dbms_output.put_line(the_output);
end;
/

select * from driver;
create or replace function team_driver_age_average(team_id in varchar2) return number
is
    No_Team_Members exception;
    total_age integer := 0;
    avg_age number := 0;
    driver_age number(2);
    cursor mycursor is
        select to_number(trunc((sysdate - birthdate) / 365))
        into driver_age
        from driver where id = team_id; 
begin
    open mycursor;
    loop
        fetch mycursor into driver_age;
        exit when mycursor%notfound;
        total_age := total_age + 1;
        avg_age := avg_age + driver_age;
    end loop;
    close mycursor;
    if total_age = 0 then
        raise No_Team_Members;
    end if;
    avg_age := avg_age / total_age;
    return avg_age;
    exception
        when No_Team_Members then
            dbms_output.put_line('Cannot calculate the average. No team members found.');
            return -1;
end;
/

declare
    avg_age number;
begin
    avg_age := team_driver_age_average('T55');
    dbms_output.put_line('Average of the team is ' || avg_age);
end;
/

alter table team
add numberofdrivers number(2);
desc team;

select * from team;
select * from driver;

create or replace procedure update_numberofdrivers
is
    cursor team_cur is
        select t.id, count(d.name) cnt
        from team t left outer join driver d
            on t.id = d.id
        group by id;
begin
    for team_rec in team_cur
    loop
        update team
        set numberofdrivers = team_rec.cnt
        where id = team_rec.id;
    end loop;
    commit;
end;
/

begin
    update_numberofdrivers;
end;
/
select * from team;