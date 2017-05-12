
CREATE TABLE cc_occ_code_mapping
  (
     id          INT PRIMARY KEY IDENTITY (1, 1),
     occ_code    VARCHAR(20),
     cc_occ_code VARCHAR(20),
	 caps_job_title VARCHAR(200) NULL 
  ) 


  CREATE TABLE #zz_cc_occ_code
  (     
     occ_code    VARCHAR(20),
     cc_occ_code VARCHAR(20)
  ) 

  

INSERT INTO #zz_cc_occ_code VALUES('ACC-C', 'ACC');
INSERT INTO #zz_cc_occ_code VALUES('ACC-S', 'ACC');
INSERT INTO #zz_cc_occ_code VALUES('TOURA', 'ACCT');
INSERT INTO #zz_cc_occ_code VALUES('ACHO', 'ACHO');
INSERT INTO #zz_cc_occ_code VALUES('ADM', 'ADM');
INSERT INTO #zz_cc_occ_code VALUES('AER', 'AER');
INSERT INTO #zz_cc_occ_code VALUES('AMG', 'AMG');
INSERT INTO #zz_cc_occ_code VALUES('ASM', 'ASM');
INSERT INTO #zz_cc_occ_code VALUES('AAST', 'ASST');
INSERT INTO #zz_cc_occ_code VALUES('ASST', 'ASST');
INSERT INTO #zz_cc_occ_code VALUES('ASST-S', 'ASST');
INSERT INTO #zz_cc_occ_code VALUES('ATOUR', 'ATOUR');
INSERT INTO #zz_cc_occ_code VALUES('AU', 'AU');
INSERT INTO #zz_cc_occ_code VALUES('AUN', 'AUN');
INSERT INTO #zz_cc_occ_code VALUES('BACK', 'BACK');
INSERT INTO #zz_cc_occ_code VALUES('BK', 'BK');
INSERT INTO #zz_cc_occ_code VALUES('BOX', 'BOX');
INSERT INTO #zz_cc_occ_code VALUES('BUSD', 'BOX');
INSERT INTO #zz_cc_occ_code VALUES('CAT', 'CAT');
INSERT INTO #zz_cc_occ_code VALUES('CEO', 'CEO');
INSERT INTO #zz_cc_occ_code VALUES('CH', 'CH');
INSERT INTO #zz_cc_occ_code VALUES('CHO', 'CHO');
INSERT INTO #zz_cc_occ_code VALUES('COND', 'COND');
INSERT INTO #zz_cc_occ_code VALUES('CONS', 'CONS');
INSERT INTO #zz_cc_occ_code VALUES('COO', 'COO');
INSERT INTO #zz_cc_occ_code VALUES('CORD', 'CORD');
INSERT INTO #zz_cc_occ_code VALUES('CORD-S', 'CORD');
INSERT INTO #zz_cc_occ_code VALUES('COUN', 'COUN');
INSERT INTO #zz_cc_occ_code VALUES('CR', 'CR');
INSERT INTO #zz_cc_occ_code VALUES('CRP', 'CRP');
INSERT INTO #zz_cc_occ_code VALUES('CRPH', 'CRPH');
INSERT INTO #zz_cc_occ_code VALUES('DAN', 'DAN');
INSERT INTO #zz_cc_occ_code VALUES('DES', 'DES');
INSERT INTO #zz_cc_occ_code VALUES('DES-S', 'DES');
INSERT INTO #zz_cc_occ_code VALUES('DIR', 'DIR');
INSERT INTO #zz_cc_occ_code VALUES('DIR-C', 'DIR');
INSERT INTO #zz_cc_occ_code VALUES('EDIR', 'DIR');
INSERT INTO #zz_cc_occ_code VALUES('DJ', 'DJ');
INSERT INTO #zz_cc_occ_code VALUES('DOM', 'DOM');
INSERT INTO #zz_cc_occ_code VALUES('DOMW', 'DOM');
INSERT INTO #zz_cc_occ_code VALUES('DR', 'DR');
INSERT INTO #zz_cc_occ_code VALUES('EAS', 'EAS');
INSERT INTO #zz_cc_occ_code VALUES('EL', 'EL');
INSERT INTO #zz_cc_occ_code VALUES('ENG', 'ENG');
INSERT INTO #zz_cc_occ_code VALUES('EO-WC', 'EOWC');
INSERT INTO #zz_cc_occ_code VALUES('EP', 'EP');
INSERT INTO #zz_cc_occ_code VALUES('EXA-S', 'EXA');
INSERT INTO #zz_cc_occ_code VALUES('FOHE', 'FOHE');
INSERT INTO #zz_cc_occ_code VALUES('HA', 'HA');
INSERT INTO #zz_cc_occ_code VALUES('INT-C', 'INT');
INSERT INTO #zz_cc_occ_code VALUES('INT-S', 'INT');
INSERT INTO #zz_cc_occ_code VALUES('LD', 'LD');
INSERT INTO #zz_cc_occ_code VALUES('LIGHT', 'LIT');
INSERT INTO #zz_cc_occ_code VALUES('LIT', 'LIT');
INSERT INTO #zz_cc_occ_code VALUES('MECH', 'MECH');
INSERT INTO #zz_cc_occ_code VALUES('MG', 'MG');
INSERT INTO #zz_cc_occ_code VALUES('MG-S', 'MG');
INSERT INTO #zz_cc_occ_code VALUES('MKTG', 'MKTG');
INSERT INTO #zz_cc_occ_code VALUES('MON', 'MON');
INSERT INTO #zz_cc_occ_code VALUES('MST', 'MST');
INSERT INTO #zz_cc_occ_code VALUES('MU', 'MU');
INSERT INTO #zz_cc_occ_code VALUES('MUS', 'MUS');
INSERT INTO #zz_cc_occ_code VALUES('MVEN', 'MVEN');
INSERT INTO #zz_cc_occ_code VALUES('NAN', 'NAN');
INSERT INTO #zz_cc_occ_code VALUES('OF', 'OF');
INSERT INTO #zz_cc_occ_code VALUES('OF-C', 'OF');
INSERT INTO #zz_cc_occ_code VALUES('OM', 'OM');
INSERT INTO #zz_cc_occ_code VALUES('OP', 'OP');
INSERT INTO #zz_cc_occ_code VALUES('PA', 'PA');
INSERT INTO #zz_cc_occ_code VALUES('PA-S', 'PA');
INSERT INTO #zz_cc_occ_code VALUES('PC', 'PC');
INSERT INTO #zz_cc_occ_code VALUES('PERAST', 'PERAT');
INSERT INTO #zz_cc_occ_code VALUES('PERAST-C', 'PERAT');
INSERT INTO #zz_cc_occ_code VALUES('PERF', 'PERF');
INSERT INTO #zz_cc_occ_code VALUES('PERM', 'PERM');
INSERT INTO #zz_cc_occ_code VALUES('PERS', 'PERS');
INSERT INTO #zz_cc_occ_code VALUES('PHR', 'PHR');
INSERT INTO #zz_cc_occ_code VALUES('PILOT', 'PILOT');
INSERT INTO #zz_cc_occ_code VALUES('PM', 'PM');
INSERT INTO #zz_cc_occ_code VALUES('PP', 'PP');
INSERT INTO #zz_cc_occ_code VALUES('PR', 'PR');
INSERT INTO #zz_cc_occ_code VALUES('PRG', 'PRG');
INSERT INTO #zz_cc_occ_code VALUES('PRINC-WC', 'PRINC');
INSERT INTO #zz_cc_occ_code VALUES('PRO', 'PRO');
INSERT INTO #zz_cc_occ_code VALUES('PROD', 'PROD');
INSERT INTO #zz_cc_occ_code VALUES('PROM', 'PROM');
INSERT INTO #zz_cc_occ_code VALUES('PROM-C', 'PROM');
INSERT INTO #zz_cc_occ_code VALUES('PUB', 'PUB');
INSERT INTO #zz_cc_occ_code VALUES('REC', 'REC');
INSERT INTO #zz_cc_occ_code VALUES('REP', 'REP');
INSERT INTO #zz_cc_occ_code VALUES('RIG', 'RIG');
INSERT INTO #zz_cc_occ_code VALUES('ROADR', 'ROADR');
INSERT INTO #zz_cc_occ_code VALUES('RUN', 'RUN');
INSERT INTO #zz_cc_occ_code VALUES('SEC', 'SEC');
INSERT INTO #zz_cc_occ_code VALUES('SH', 'SH');
INSERT INTO #zz_cc_occ_code VALUES('SM', 'SM');
INSERT INTO #zz_cc_occ_code VALUES('SND', 'SND');
INSERT INTO #zz_cc_occ_code VALUES('SNG', 'SNG');
INSERT INTO #zz_cc_occ_code VALUES('SPON', 'SPON');
INSERT INTO #zz_cc_occ_code VALUES('SRAD', 'SRAD');
INSERT INTO #zz_cc_occ_code VALUES('STF', 'STF');
INSERT INTO #zz_cc_occ_code VALUES('SU', 'SU');
INSERT INTO #zz_cc_occ_code VALUES('TCH', 'TCH');
INSERT INTO #zz_cc_occ_code VALUES('TECH', 'TCH');
INSERT INTO #zz_cc_occ_code VALUES('TL', 'TL');
INSERT INTO #zz_cc_occ_code VALUES('TOUR', 'TOUR');
INSERT INTO #zz_cc_occ_code VALUES('VIDD', 'VIDD');
INSERT INTO #zz_cc_occ_code VALUES('VIDN', 'VIDN');
INSERT INTO #zz_cc_occ_code VALUES('VIDO', 'VIDO');
INSERT INTO #zz_cc_occ_code VALUES('VIDR', 'VIDR');
INSERT INTO #zz_cc_occ_code VALUES('VP', 'VP');
INSERT INTO #zz_cc_occ_code VALUES('VPC-S', 'VPCS');
INSERT INTO #zz_cc_occ_code VALUES('VPD1', 'VPD1');
INSERT INTO #zz_cc_occ_code VALUES('VPS', 'VPS');
INSERT INTO #zz_cc_occ_code VALUES('WEBMA', 'WEBMA');
INSERT INTO #zz_cc_occ_code VALUES('WR', 'WR');
INSERT INTO #zz_cc_occ_code VALUES('WRA', 'WRA');
INSERT INTO #zz_cc_occ_code VALUES('WWF', 'WWF');


INSERT INTO dbo.cc_occ_code_mapping ( occ_code, cc_occ_code, caps_job_title)
SELECT DISTINCT t1.Occ_Code, CONCAT('+', t1.cc_occ_code), hso.Description FROM #zz_cc_occ_code t1
INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.Occ_Code = t1.occ_code
