-- Create View
-- Create a view called find_total that displays each customer’s information (id, name, surname and the
-- total number of items the customer bought). Customers who have not bought anything must also be
-- listed, with 0 items. Sort the list by customer id in ascending order, then display the contents of the
-- view find_total.
create or replace view find_total as
select c.cid, custname, custsurname, nvl(sum(quantity), 0) noofitemsbought
from cust c left outer join receipt r
    on(c.cid = r.cid) full join receipt_details d
    on(d.rid = r.rid)
group by c.cid, custname, custsurname
order by c.cid asc;

select * from find_total;

-- PLSQL_Lab25_1.sql
-- Write a function called find_total_sales that takes a year as an input parameter and returns the total
-- sales amount for that year. If there are no sales in the given year, the function must return 0.
-- Write a PL/SQL program block that prompts the user for a year with ACCEPT, calls the function and
-- displays the result. If the total is 0, display No sales in year: <year>. Otherwise, display Sales in
-- <year>: <total>.
-- Hint: an aggregate function such as SUM returns NULL, not 0, when no rows match, and it does not raise
-- NO_DATA_FOUND.
create or replace function find_total_sales(f_year number) return number
is
    total_sales number;
begin
    select nvl(sum(total), 0)
    into total_sales
    from receipt
    where to_number(to_char(rdate, 'yyyy')) = f_year;
    return total_sales;
end;
/

accept f_year number prompt 'Enter the year to find the total sales:';

declare
    total_sales number;
begin
    total_sales := find_total_sales(2025);
    if total_sales = 0 then
        dbms_output.put_line('No sales in year: ' || 2025);
    else
        dbms_output.put_line('Sales in ' || 2025 || ': ' || total_sales);
    end if;
end;
/