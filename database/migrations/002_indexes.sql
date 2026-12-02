-- Supports filtering bookings by city and a created_at range, then narrowing
-- by organisation and status.
CREATE INDEX idx_booking_city_created_org_status
ON hotel_bookings (
    city,
    created_at,
    org_id,
    status
);

-- Foreign key lookups and cascading deletes on booking_events.
CREATE INDEX idx_booking_events_booking_id
ON booking_events (booking_id);
