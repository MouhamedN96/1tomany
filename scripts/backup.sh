#!/bin/sh
# ============================================
# MCP Hub Backup Script
# ============================================

set -e

BACKUP_DIR="/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-7}

echo "[$(date)] Starting backup..."

# Backup PostgreSQL
echo "Backing up PostgreSQL..."
PGBACKUP="${BACKUP_DIR}/postgres_${TIMESTAMP}.sql.gz"
pg_dump -h postgres -U ${POSTGRES_USER:-mcp} ${POSTGRES_DB:-mcp_data} | gzip > "${PGBACKUP}"
echo "PostgreSQL backup: ${PGBACKUP}"

# Backup MongoDB
echo "Backing up MongoDB..."
MONGOBACKUP="${BACKUP_DIR}/mongodb_${TIMESTAMP}"
mongodump --host mongodb --username ${MONGO_USER:-admin} --password ${MONGO_PASSWORD:-admin123} --out "${MONGOBACKUP}"
tar czf "${MONGOBACKUP}.tar.gz" -C "${BACKUP_DIR}" "mongodb_${TIMESTAMP}"
rm -rf "${MONGOBACKUP}"
echo "MongoDB backup: ${MONGOBACKUP}.tar.gz"

# Backup Redis
echo "Backing up Redis..."
REDISBACKUP="${BACKUP_DIR}/redis_${TIMESTAMP}.rdb"
cp /data/redis/dump.rdb "${REDISBACKUP}" 2>/dev/null || echo "Redis backup skipped (no dump.rdb)"

# Backup MindsDB data
echo "Backing up MindsDB..."
MINDSDBBACKUP="${BACKUP_DIR}/mindsdb_${TIMESTAMP}.tar.gz"
tar czf "${MINDSDBBACKUP}" -C /data mindsdb/
echo "MindsDB backup: ${MINDSDBBACKUP}"

# Upload to S3 (if configured)
if [ -n "${S3_BUCKET}" ]; then
    echo "Uploading backups to S3..."
    for file in ${BACKUP_DIR}/*_${TIMESTAMP}*; do
        aws s3 cp "${file}" "s3://${S3_BUCKET}/mcp-hub-backups/" || echo "S3 upload failed for ${file}"
    done
fi

# Cleanup old backups
echo "Cleaning up old backups (older than ${RETENTION_DAYS} days)..."
find ${BACKUP_DIR} -name "*.gz" -mtime +${RETENTION_DAYS} -delete
find ${BACKUP_DIR} -name "*.sql" -mtime +${RETENTION_DAYS} -delete
find ${BACKUP_DIR} -name "*.rdb" -mtime +${RETENTION_DAYS} -delete

echo "[$(date)] Backup completed successfully"
