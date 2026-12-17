-- PLSQL_Lab23_1.sql
-- Create a view called find_total based on the customer number, first name, last name and the total
-- number of phones purchased by each customer. The view should display one row for each customer,
-- including customers who have not made any purchases. Display the contents of find_total in ascending
-- order by customer number.
create or replace view find_total as
select c.customerno, firstname, lastname, sum(quantity) totalphonesbought
from storecustomer c left outer join purchase p
    on (c.customerno = p.customerno)
group by c.customerno, firstname, lastname
order by c.customerno asc;

select * from find_total;

-- PLSQL_Lab23_2.sql
-- Create a view called product_report based on the phone ID, model name and total quantity sold for
-- each phone model. Display the contents of product_report in ascending order by phone ID and model
-- name.
create or replace view product_report as
select m.phoneid, modelname, sum(quantity) totalquantitysold
from phonemodel m left outer join purchase p
    on (m.phoneid = p.phoneid)
group by m.phoneid, modelname
order by m.phoneid asc, modelname asc;

select * from product_report;

-- PLSQL_Lab23_3.sql
-- Write the function find_total_sales that gets the year as input parameter, finds and returns the
-- total sales amount for the specified year. If no purchases are found for the specified year, handle the
-- NO_DATA_FOUND exception and display an appropriate message and Return 0 when no purchases
-- are found.
-- Write an anonymous PL/SQL block to test your function for the years 2026 and 2025. Display the total
-- sales amount for each year.
create or replace function find_total_sales(p_year number) return number
is
    total_sale number;
begin
    select sum(amount)
    into total_sale
    from purchase 
    where to_number(to_char(purchasedate, 'yyyy')) = p_year;

    if total_sale is null then
        dbms_output.put_line('No purchases found for year ' || p_year);
        return 0;
    end if;

    return total_sale;
end;
/

begin
    dbms_output.put_line('Total sales: ' || find_total_sales(2026) || CHR(10));
    dbms_output.put_line('Total sales: ' || find_total_sales(2027));
end;
/