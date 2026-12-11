-- The attendance capacity trigger locks an event row with SELECT FOR UPDATE.
-- Members may read visible events but are not allowed to update them, so RLS
-- filters that locking read and the trigger incorrectly reports "not found".
-- Run this internal guard as its owner; the event_attendees insert policy
-- still validates the caller, their own user_id, event visibility and price.
alter function app.guard_event_attendee_insert() security definer;
alter function app.guard_event_attendee_insert() set search_path = '';
