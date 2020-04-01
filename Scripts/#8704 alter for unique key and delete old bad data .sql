ALTER TABLE CapsPay.Sys_Security_Securable_Api_Url
  ADD CONSTRAINT UQ_Sys_Security_Securable_API_URL UNIQUE (api_url_id, sys_security_securable_id);

IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
  DROP TABLE #tmp;

SELECT ip.*,
       row_number()
         OVER(
           PARTITION BY ip.api_url_id, ip.sys_security_securable_id
           ORDER BY ip.sys_security_securable_api_url_id) AS rownum
INTO   #tmp
FROM   CapsPay.Sys_Security_Securable_Api_Url ip
JOIN   (SELECT api_url_id,
               sys_security_securable_id
        FROM   CapsPay.Sys_Security_Securable_Api_Url secapi
        GROUP  BY
         api_url_id,
         sys_security_securable_id
        HAVING
         COUNT(*) > 1) AS a ON ip.api_url_id = a.api_url_id
                               AND ip.sys_security_securable_id = a.sys_security_securable_id

DELETE FROM CapsPay.Sys_Security_Securable_Api_Url
WHERE  sys_security_securable_api_url_id IN (SELECT sys_security_securable_api_url_id
                                             FROM   #tmp
                                             WHERE  rownum > 1) 
