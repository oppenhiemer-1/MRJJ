-- Phone app lock (plan 10.1): minutes in the background before the rep app asks for Face ID, fingerprint or
-- the phone passcode again. 0 locks on every return. Delivered to phones through sync like the other settings.
insert into settings (key, value) values ('app_lock_minutes', 5)
on conflict (key) do nothing;
