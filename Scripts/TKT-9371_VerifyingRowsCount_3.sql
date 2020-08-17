
/* Verifying Record Counts before swithing the table names */

SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Gross						(NOLOCK)
SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Gross_Pt					(NOLOCK)

SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Billing_Tax				(NOLOCK)
SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Billing_Tax_Pt				(NOLOCK)

SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax								(NOLOCK)
SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax_Pt							(NOLOCK)

SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Billing_Fee				(NOLOCK)
SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Billing_Fee_Pt				(NOLOCK)

SELECT COUNT(*) FROM CapsPay.Tc_Fringe								(NOLOCK)
SELECT COUNT(*) FROM CapsPay.Tc_Fringe_Pt							(NOLOCK)
