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

CREATE OR REPLACE PROCEDURE Company_Support_Amount (user_company in VARCHAR2)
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




