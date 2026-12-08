# pg_dump 16 + AWS CLI (S3 API) for the nightly backup job.
FROM amazon/aws-cli:2.43.4
RUN dnf install -y postgresql16 && dnf clean all
COPY --chmod=755 backup.sh /usr/local/bin/backup.sh
ENTRYPOINT ["/usr/local/bin/backup.sh"]
