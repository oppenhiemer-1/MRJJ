-- Pull reads every mirrored table in server_seq order (plan section 8). Only stores and visits had an
-- index on it, so each pull page scanned and sorted the whole of store_contacts, photos, tasks and targets.
create index if not exists store_contacts_server_seq_idx on store_contacts (server_seq);
create index if not exists photos_server_seq_idx on photos (server_seq);
create index if not exists tasks_server_seq_idx on tasks (server_seq);
create index if not exists targets_server_seq_idx on targets (server_seq);
