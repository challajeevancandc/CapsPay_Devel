
CREATE TABLE cc_handling_fee_mapping
  (
     id          INT PRIMARY KEY IDENTITY (1, 1),
     fee_code    VARCHAR(20),
     cc_fee_code VARCHAR(20)
  ) 
;


INSERT INTO cc_handling_fee_mapping VALUES('POST', 'POSTAGE');
INSERT INTO cc_handling_fee_mapping VALUES('POSG', 'POSTAGE');
INSERT INTO cc_handling_fee_mapping VALUES('PD', 'ADVPER');
INSERT INTO cc_handling_fee_mapping VALUES('HFFL', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('HFTG', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('HFMU-EO', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('HFMT', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('BANKF', 'BANKF');
INSERT INTO cc_handling_fee_mapping VALUES('HFMU', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('POS', 'POSTAGE');
INSERT INTO cc_handling_fee_mapping VALUES('HF', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('HFLVS', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('HFLVS', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('HFMT-EO', 'HANDLING');
INSERT INTO cc_handling_fee_mapping VALUES('WIRE', 'WIRETRAN');
