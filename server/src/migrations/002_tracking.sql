-- Background tracking thresholds (plan section 9), delivered to phones through sync like the others.
insert into settings (key, value) values
  ('tracking_distance_m', 50),
  ('tracking_interval_s', 60),
  ('tracking_heartbeat_minutes', 5),
  ('tracking_keep_days', 7)
on conflict (key) do nothing;

create index if not exists shifts_open_idx on shifts (rep_id) where ended_at is null;
