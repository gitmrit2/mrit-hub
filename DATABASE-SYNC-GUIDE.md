# Database Sync Guide

## Apply All Migrations on New System

Run this single command to apply all pending migrations:

```bash
# Unix/Mac/Linux
cat database/migrations/*.sql | docker exec -i mrit-postgres psql -U mrit_admin -d mrit_hub

# Windows (PowerShell)
Get-Content database/migrations/*.sql | docker exec -i mrit-postgres psql -U mrit_admin -d mrit_hub

# Windows (CMD) - Run each file individually
docker exec -i mrit-postgres psql -U mrit_admin -d mrit_hub < database/migrations/010-populate-faculty.sql
```

## Latest Migration (010-populate-faculty.sql)

**What it does:**
- Adds 4 new columns to `faculty` table
- Populates 30 faculty members (MRIT0001-MRIT0030)
- Creates user accounts for all faculty
- Assigns HODs to all 10 departments

**To apply only this migration:**

```bash
docker exec -i mrit-postgres psql -U mrit_admin -d mrit_hub < database/migrations/010-populate-faculty.sql
```

## Verify Migration

```bash
docker exec -it mrit-postgres psql -U mrit_admin -d mrit_hub -c "SELECT COUNT(*) FROM faculty;"
# Should return 33 (3 original + 30 new)

docker exec -it mrit-postgres psql -U mrit_admin -d mrit_hub -c "SELECT dept_name, COUNT(f.id) as faculty_count FROM department d LEFT JOIN faculty f ON d.id = f.dept_id GROUP BY d.dept_name ORDER BY d.dept_name;"
# Should show 3 faculty per department
```

## Test Credentials

All faculty accounts use:
- **Email:** `<name>@mysururoyal.org` (e.g., `rajesh.kumar@mysururoyal.org`)
- **Password:** `password123`
