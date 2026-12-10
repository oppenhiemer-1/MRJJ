-- The phone app also ships on Android (sideloaded APK), so the version check (plan 14) needs an android row.
alter table app_versions drop constraint app_versions_platform_check;
alter table app_versions add constraint app_versions_platform_check check (platform in ('ios', 'windows', 'android'));
insert into app_versions (platform, latest, min_supported) values ('android', '1.0.0', '1.0.0') on conflict do nothing;
