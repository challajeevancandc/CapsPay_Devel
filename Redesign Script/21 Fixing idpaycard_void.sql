SELECT eor_tax.idPay_Card_Void,pc.idTimecard_header
INTO #tmp_eor_tax
FROM dbo.ps_eor_tax eor_tax
JOIN dbo.pc_pay_card pc ON pc.idPay_Card=eor_tax.idPay_Card_Void AND pc.Deleted=0
WHERE --eor_tax.Deleted=0 AND 
eor_tax.idPay_Card_Void is NOT NULL

--As discussed with Pati, need not replace with tc, as MTF will be at ps level

--SELECT eor_tax.idPay_Card_Void,pc.idTimecard_header
--INTO #tmp_ded
--FROM dbo.ps_deduction eor_tax
--JOIN dbo.pc_pay_card pc ON pc.idPay_Card=eor_tax.idPay_Card_Void AND pc.Deleted=0
--WHERE --eor_tax.Deleted=0 AND 
--eor_tax.idPay_Card_Void is NOT NULL

SELECT eor_tax.idPay_Card_Void,pc.idTimecard_header
INTO #tmp_payment
FROM dbo.ps_payment eor_tax
JOIN dbo.pc_pay_card pc ON pc.idPay_Card=eor_tax.idPay_Card_Void AND pc.Deleted=0
WHERE --eor_tax.Deleted=0 AND 
eor_tax.idPay_Card_Void is NOT NULL

ALTER TABLE dbo.ps_eor_tax ADD Timecard_Header_Void_Id BIGINT

--ALTER TABLE dbo.ps_deduction ADD Timecard_Header_Void_Id BIGINT

ALTER TABLE dbo.ps_payment ADD Timecard_Header_Void_Id BIGINT


UPDATE dbo.ps_eor_tax
SET Timecard_Header_Void_Id=tmp.idTimecard_header
FROM dbo.ps_eor_tax eor_tax
JOIN #tmp_eor_tax tmp ON tmp.idPay_Card_Void = eor_tax.idPay_Card_Void

--UPDATE dbo.ps_deduction
--SET Timecard_Header_Void_Id=tmp.idTimecard_header
--FROM dbo.ps_deduction eor_tax
--JOIN #tmp_eor_tax tmp ON tmp.idPay_Card_Void = eor_tax.idPay_Card_Void

UPDATE dbo.ps_payment
SET Timecard_Header_Void_Id=tmp.idTimecard_header
FROM dbo.ps_payment eor_tax
JOIN #tmp_eor_tax tmp ON tmp.idPay_Card_Void = eor_tax.idPay_Card_Void




--ALTER TABLE dbo.Ps_Deduction ADD Pay_Sheet_Void_Id INT
