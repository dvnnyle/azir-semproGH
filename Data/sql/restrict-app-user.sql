USE krisisdb;

-- Remove any broader grants first, then give the application account only the
-- data operations it needs; it cannot create, alter, or drop database objects.
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'krisisapp'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON krisisdb.* TO 'krisisapp'@'%';
