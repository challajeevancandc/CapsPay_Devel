CREATE TABLE cc_payment_term_mapping
(
pay_term VARCHAR(50),
cc_pay_term VARCHAR(50)
);

INSERT INTO cc_payment_term_mapping VALUES('NET 0 ACH', 'Direct Debit');
INSERT INTO cc_payment_term_mapping VALUES('NET 00 ACH', 'Direct Debit');
INSERT INTO cc_payment_term_mapping VALUES('NET 00 CK', 'C.O.D.');
INSERT INTO cc_payment_term_mapping VALUES('NET 00 EFT', 'C.O.D.');
INSERT INTO cc_payment_term_mapping VALUES('NET 00 W', 'C.O.D.');
INSERT INTO cc_payment_term_mapping VALUES('NET 03 ACH', 'DD Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 03 CK', 'Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 03 EFT', 'Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 03 W', 'Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 05 CK', 'Net 5 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 05 W', 'Net 5 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 05 ACH', 'DD Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 07 ACH', 'DD Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 07 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 07 EFT', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 07 W', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 10 ACH', 'DD Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 10 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 10 EFT', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 14 ACH', 'DD Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 14 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 14 EFT', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 14 W', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 15 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 15 EFT', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 15 W', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 21 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 3 ACH', 'DD Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 3 CK', 'Net 3 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 30', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 30 ACH', 'DD Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 30 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 30 EFT', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 30 W', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 5 CK', 'Net 5 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 7 ACH', 'DD Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('NET 7 CK', 'Net 7 Days');
INSERT INTO cc_payment_term_mapping VALUES('PPD DRAW', 'Prepayment');
INSERT INTO cc_payment_term_mapping VALUES('WIRE', 'Wire');
INSERT INTO cc_payment_term_mapping VALUES('COD ACH', 'Direct Debit');
INSERT INTO cc_payment_term_mapping VALUES('COD CK', 'COD');
INSERT INTO cc_payment_term_mapping VALUES('COD EFT', 'Direct Debit');
INSERT INTO cc_payment_term_mapping VALUES('ACH W DEP', 'Direct Debit');
