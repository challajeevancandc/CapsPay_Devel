USE caps_pay_payroll_Dev_Redesign
GO

UPDATE cf_fee_gl
SET idglacct = gl.idglacct
FROM cf_fee_gl fgl JOIN pr_gl_acct gl ON fgl.acct_id = gl.gl_acct
GO

UPDATE cf_fee_type
SET idglacct = gl.idglacct
FROM cf_fee_type fgl JOIN pr_gl_acct gl ON fgl.acct_id = gl.gl_acct
GO

--ALTER TABLE cf_fee_gl DROP COLUMN acct_id
--GO
--ALTER TABLE cf_fee_type DROP COLUMN acct_id
--GO