-- shared/definitions/40_shared_schema.sql   (synced to projects/<domain>/sources/definitions/)



DEFINE SECURE VIEW SALES_DB_DEV.SHARED.ORDERS
  COMMENT = 'Shareable view of ORDERS for Secure Data Sharing'
AS
SELECT 
    ORDER_ID,
    CUSTOMER_ID,
    ORDER_TS,
    STATUS,
    AMOUNT_USD

FROM SALES_DB_DEV.PRIVATE.VW_ORDERS;
 
GRANT ALL PRIVILEGES ON VIEW SALES_DB_DEV.SHARED.ORDERS TO DATABASE ROLE SALES_DB_DEV.DB_ADMIN;




