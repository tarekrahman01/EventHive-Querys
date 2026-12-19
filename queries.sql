-- Query 1
select
    b.id as booking_id,
    u.name as attendee_name,
    e.id as event_id,
    e.title as event_title,
    b.tickets_booked as tickets_booked,
    b.total_price as total_price,
    b.status as status
from
    bookings as b
    inner join users as u on u.id = b.attendee_id
    inner join events as e on e.id = b.event_id
order by
    b.id asc


-- Query 2
select
    e.id       as event_id,
    e.title    as title,
    e.category as category
from events as e
where not exists (
    select 1
    from bookings as b
    where b.event_id = e.id
)
order by e.id asc;