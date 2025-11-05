#!/bin/bash
# ============================================
# MCP Hub Restore Script
# ============================================

set -e

BACKUP_DIR="/backups"

echo "=================================="
echo "MCP Hub - Restore from Backup"
echo "=================================="
echo ""

# List available backups
echo "Available backups:"
echo ""
echo "PostgreSQL:"
ls -lh ${BACKUP_DIR}/postgres_*.sql.gz 2>/dev/null || echo "  No PostgreSQL backups found"
echo ""
echo "MongoDB:"
ls -lh ${BACKUP_DIR}/mongodb_*.tar.gz 2>/dev/null || echo "  No MongoDB backups found"
echo ""
echo "MindsDB:"
ls -lh ${BACKUP_DIR}/mindsdb_*.tar.gz 2>/dev/null || echo "  No MindsDB backups found"
echo ""

# Get backup timestamp from user
read -p "Enter backup timestamp (YYYYMMDD_HHMMSS) or 'latest': " TIMESTAMP

if [ "$TIMESTAMP" = "latest" ]; then
    TIMESTAMP=$(ls -1 ${BACKUP_DIR}/postgres_*.sql.gz 2>/dev/null | tail -n1 | grep -oP '\d{8}_\d{6}')
    if [ -z "$TIMESTAMP" ]; then
        echo "Error: No backups found"
        exit 1
    fi
    echo "Using latest backup: $TIMESTAMP"
fi

# Confirm
echo ""
echo "WARNING: This will overwrite current data!"
read -p "Are you sure you want to restore? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Restore cancelled"
    exit 0
fi

# Restore PostgreSQL
if [ -f "${BACKUP_DIR}/postgres_${TIMESTAMP}.sql.gz" ]; then
    echo "Restoring PostgreSQL..."
    gunzip < "${BACKUP_DIR}/postgres_${TIMESTAMP}.sql.gz" | \
        psql -h postgres -U ${POSTGRES_USER:-mcp} ${POSTGRES_DB:-mcp_data}
    echo "PostgreSQL restored successfully"
else
    echo "PostgreSQL backup not found, skipping..."
fi

# Restore MongoDB
if [ -f "${BACKUP_DIR}/mongodb_${TIMESTAMP}.tar.gz" ]; then
    echo "Restoring MongoDB..."
    TEMP_DIR="/tmp/mongodb_restore_$$"
    mkdir -p "${TEMP_DIR}"
    tar xzf "${BACKUP_DIR}/mongodb_${TIMESTAMP}.tar.gz" -C "${TEMP_DIR}"
    mongorestore --host mongodb --username ${MONGO_USER:-admin} --password ${MONGO_PASSWORD:-admin123} "${TEMP_DIR}/mongodb_${TIMESTAMP}"
    rm -rf "${TEMP_DIR}"
    echo "MongoDB restored successfully"
else
    echo "MongoDB backup not found, skipping..."
fi

# Restore MindsDB
if [ -f "${BACKUP_DIR}/mindsdb_${TIMESTAMP}.tar.gz" ]; then
    echo "Restoring MindsDB..."
    tar xzf "${BACKUP_DIR}/mindsdb_${TIMESTAMP}.tar.gz" -C /data/
    echo "MindsDB restored successfully"
else
    echo "MindsDB backup not found, skipping..."
fi

echo ""
echo "Restore completed!"
echo "Please restart services:"
echo "  docker-compose restart"
