INSERT INTO hotel_bookings (
    id,
    org_id,
    hotel_id,
    city,
    checkin_date,
    checkout_date,
    amount,
    status,
    created_at
)

SELECT
    gen_random_uuid(),
    gen_random_uuid(),
    'hotel-' || gs,
    (ARRAY['delhi','mumbai','pune','bangalore'])[floor(random()*4+1)],
    CURRENT_DATE,
    CURRENT_DATE + 3,
    round((random()*10000)::numeric,2),
    (ARRAY['confirmed','pending','cancelled','refunded'])[floor(random()*4+1)],
    NOW() - (random()*30 || ' days')::interval
FROM generate_series(1,100) gs;