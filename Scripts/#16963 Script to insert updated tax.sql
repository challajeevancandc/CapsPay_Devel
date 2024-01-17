IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Symmetry_Taxes_Tax_Locals
    WHERE uTaxID = '41-000-0000-ER_WC-000'
          AND taxEffectiveDate = '2024-01-01'
)
BEGIN
    INSERT INTO CapsPay.Symmetry_Taxes_Tax_Locals
    (
        [taxID],
        [uTaxID],
        [resrate],
        [nonresrate],
        [credit],
        [ratetype],
        [taxlimit],
        [taxLimitPeriod],
        [minimumtax],
        [minimumwage],
        [base],
        [exemptionAmt],
        [flags],
        [taxInstallationDate],
        [taxEffectiveDate],
        [lua],
        [isEnabled],
        [benefit125],
        [benefitHSA],
        [benefitFSA],
        [benefit401K],
        [benefit403B],
        [benefit457],
        [benefitSimpleIRA],
        [employer125],
        [employerHSA],
        [employerFSA],
        [employer401K],
        [employer403B],
        [employer457],
        [employerSimpleIRA],
        [benefitFSADC],
        [benefitRoth401K],
        [benefitRoth403B],
        [benefitRoth457],
        [employerFSADC],
        [employerRoth401K],
        [employerRoth403B],
        [employerRoth457]
    )
    VALUES
    (0, '41-000-0000-ER_WC-000', 0.01, 0.01, 0, 42, 0, 1, 0, 0, 0, 0, 0, '2023-11-29', '2024-01-01', NULL, 1, 1, 1, 1,
     1  , 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0);
END;
ELSE
BEGIN
    SELECT 'AlreadyExists';
END;