--definition files only loop over the project's databases list and call macros, so they are identical in every project



DEFINE ROLE SALES_DB_DEV_ADMIN COMMENT = 'All privileges on SALES_DB_DEV and its warehouse';
DEFINE ROLE SALES_DB_DEV_RO    COMMENT = 'Read-only access to SALES_DB_DEV.PUBLIC secure views';
 
GRANT ROLE SALES_DB_DEV_RO    TO ROLE SALES_DB_DEV_ADMIN;   -- admins can read what readers read
GRANT ROLE SALES_DB_DEV_ADMIN TO ROLE SYSADMIN;          -- SYSADMIN sits above every database admin
 
DEFINE WAREHOUSE SALES_DB_DEV_WH
  WITH WAREHOUSE_SIZE = 'XSMALL'
       AUTO_SUSPEND = 60
       AUTO_RESUME = TRUE
       INITIALLY_SUSPENDED = TRUE
       COMMENT = 'Dedicated compute for SALES_DB_DEV';
 
GRANT ALL PRIVILEGES ON WAREHOUSE SALES_DB_DEV_WH TO ROLE SALES_DB_DEV_ADMIN;
GRANT USAGE          ON WAREHOUSE SALES_DB_DEV_WH TO ROLE SALES_DB_DEV_RO;



DEFINE ROLE POS_DB_DEV_ADMIN COMMENT = 'All privileges on POS_DB_DEV and its warehouse';
DEFINE ROLE POS_DB_DEV_RO    COMMENT = 'Read-only access to POS_DB_DEV.PUBLIC secure views';
 
GRANT ROLE POS_DB_DEV_RO    TO ROLE POS_DB_DEV_ADMIN;   -- admins can read what readers read
GRANT ROLE POS_DB_DEV_ADMIN TO ROLE SYSADMIN;          -- SYSADMIN sits above every database admin
 
DEFINE WAREHOUSE POS_DB_DEV_WH
  WITH WAREHOUSE_SIZE = 'XSMALL'
       AUTO_SUSPEND = 60
       AUTO_RESUME = TRUE
       INITIALLY_SUSPENDED = TRUE
       COMMENT = 'Dedicated compute for POS_DB_DEV';
 
GRANT ALL PRIVILEGES ON WAREHOUSE POS_DB_DEV_WH TO ROLE POS_DB_DEV_ADMIN;
GRANT USAGE          ON WAREHOUSE POS_DB_DEV_WH TO ROLE POS_DB_DEV_RO;

