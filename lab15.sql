--Parking DB SQL Queries:
--Q1: Show the violation types whose total fine amount is greater than 500.
select violation, sum(amount) total_amount
from fines
group by violation
having sum(amount) > 500;
--Q2: List all owners with their plate numbers. If an owner has no vehicle, show 'No vehicle'.
select full_name, nvl(plate_no, 'No vehicle')
from owners o
left outer join vehicles v
    on(o.owner_id = v.owner_id)
order by full_name;
--Q3: List the owners who own at least one vehicle that has received a fine.
select full_name
from owners
where owner_id = any (
    select owner_id
    from vehicles v
    join fines f
        on (v.plate_no = f.plate_no));
--Q4: List the zones that have at least one UNPAID fine.
select zone_name
from zones
where zone_id = any (
    select zone_id
    from fines
    where paid_date is null);
--Q5: List the fines whose amount is greater than ALL amounts of OVERSTAY and NO_PARKING fines.
select fine_id, violation, amount
from fines
where amount > all (
    select amount
    from fines
    where violation in ('OVERSTAY', 'NO_PARKING'));
--Q6: List the parking sessions whose amount paid is above the average amount paid in their own zone.
select session_id, zone_id, amount_paid
from parking_sessions p1
where amount_paid > ( 
    select avg(amount_paid)
    from parking_sessions
    where p1.zone_id = zone_id);
--Q7: For owners with UNPAID fines, show name, number of unpaid fines and total unpaid amount, but
--only if that total is above the average amount of all fines. Show the highest total first.
select full_name, count(fine_id), sum(amount)
from owners o
join vehicles v
    on(o.owner_id = v.owner_id)
join fines f
    on(v.plate_no = f.plate_no)
where paid_date is null
group by full_name
having sum(amount) > (
    select avg(amount)
    from fines)
order by sum(amount) desc;
--Q8: For each zone, show the session(s) with the highest amount paid.
select zone_id, session_id, plate_no, amount_paid
from parking_sessions
where (zone_id, amount_paid) in (
    select zone_id, max(amount_paid)
    from parking_sessions
    group by zone_id)
order by zone_id;
--Q9: For each violation show how many fines are PAID, UNPAID and APPEALED in three separate
--columns.
select * from fines;
select violation, count(case when status = 'PAID' then 1 end) paid,
                    count(case when status = 'UNPAID' then 1 end) unpaid,
                    count(case when status = 'APPEALED' then 1 end) appealed
from fines
group by violation;
--Q10: Find the vehicles that have parked in every zone of the 'Center' district.
select plate_no
from parking_sessions p
join zones z
    on(z.zone_id = p.zone_id)
group by plate_no
having count(distinct z.zone_id) = (
    select count(distinct zone_id)
    from zones
    where district = 'Center');
--Q11: For completed sessions, show per zone the number of sessions and the average and maximum
--duration in hours (2 decimals). Keep zones whose average is above 2.5 hours, longest average first.
select * from parking_sessions;
select zone_name, count(session_id) completed_sessions, round(avg(end_time - start_time) * 24, 2) avg_hours, round(max(end_time - start_time) * 24, 2) max_hours
from parking_sessions p
join zones z
    on (p.zone_id = z.zone_id)
where end_time is not null and end_time < sysdate
group by zone_name
having round(avg(end_time - start_time) * 24, 2) > 2.5
order by round(avg(end_time - start_time) * 24, 2) desc;
--Q12: For every owner show the number of vehicles and the number of fines. Owners with nothing must
--show 0.
select * from owners;
select full_name, count(distinct v.plate_no) vehicles, count(distinct fine_id) fines
from owners o
left outer join vehicles v
    on (o.owner_id = v.owner_id)
left outer join fines f
    on (f.plate_no = v.plate_no)
group by full_name
order by count(v.plate_no) desc;
--Q13: For each owner who has received at least one fine, calculate the total fine amount, the total
--amount paid, and the collection percentage (the percentage of the total fine amount that has been
--paid). List only owners whose collection percentage is below 50%, ordered from the lowest to the
--highest collection percentage.
select * from fines;
select full_name, sum(amount) total_fines, nvl(sum(case when status = 'PAID' then amount end), 0) paid_amount, round(nvl(sum(case when status = 'PAID' then amount end), 0) / sum(amount) * 100, 1) collection_pct
from owners o join vehicles v
    on (o.owner_id = v.owner_id) join fines f
    on (v.plate_no = f.plate_no)
group by full_name
having count(distinct fine_id) > 0 and round(nvl(sum(case when status = 'PAID' then amount end), 0) / sum(amount) * 100, 1) < 50
order by round(nvl(sum(case when status = 'PAID' then amount end), 0) / sum(amount) * 100, 1);