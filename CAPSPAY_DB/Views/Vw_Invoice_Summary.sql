CREATE VIEW CapsPay.Vw_Invoice_Summary
AS
-- #2361: AR Automation to Oracle
-- select * from Capspay.Vw_invoice_summary where invoice_num = 1000657689
	SELECT 
		cli.cc_prodco, MIN(proj.cc_project) AS cc_project, cli.client_name, 
		MIN(proj.proj_name) AS proj_name, t.invoice_num, SUM(t.amount) as invoice_total, 
		t.pay_date as invoice_date, MIN(cbc.email) AS email, MIN(cbc.Production_Company) AS Production_Company
	FROM Capspay.Vw_invoice_subtotal t
	JOIN Capspay.pa_batch ba
		ON t.batch_id = ba.batch_id
		AND ba.is_deleted = 0
	JOIN Capspay.cl_project proj
		ON ba.project_id = proj.project_id
		AND proj.is_deleted = 0
	JOIN Capspay.cl_client cli
		ON proj.client_id = cli.client_id
		AND cli.is_deleted = 0
	LEFT JOIN Capspay.Cl_Client_Billing_Contact cbc
		ON cli.client_id = cbc.client_id
		AND cbc.is_deleted = 0
		AND cbc.Addr_Type = 'P'
	GROUP BY cli.cc_prodco, cli.client_name, t.invoice_num, t.pay_date