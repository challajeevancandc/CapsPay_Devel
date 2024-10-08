IF NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Pr_Tax_Type
        WHERE
            Tax_Type IN (
                            '80-000-0000-FIT-000', '81-000-0000-PIT-000', '82-000-0000-PIT-000', '83-000-0000-PIT-000',
                            '84-000-0000-PIT-000', '85-000-0000-PIT-000', '86-000-0000-PIT-000', '87-000-0000-PIT-000',
                            '88-000-0000-PIT-000', '89-000-0000-PIT-000', '90-000-0000-PIT-000', '91-000-0000-PIT-000',
                            '92-000-0000-PIT-000', '93-000-0000-PIT-000'
                        )
    )
    BEGIN


        DECLARE @max_symmetry_id BIGINT =
                    (
                        SELECT
                            MAX(Symmetry_Id)
                        FROM
                            CapsPay.Pr_Tax_Type
                    );

        DECLARE @max_Sort_Order INT =
                    (
                        SELECT
                            MAX(Sort_Order)
                        FROM
                            CapsPay.Pr_Tax_Type
                    );


        INSERT INTO CapsPay.Pr_Tax_Type
            (
                Tax_Type,
                Description,
                Symmetry_Id,
                Overhead_Type,
                Overhead_Type_Cc,
                Overhead_Type_Uf,
                State,
                Is_Employer,
                Is_Fed,
                Is_State,
                Is_Local,
                Is_Symmetry,
                Is_Rate_Available,
                Is_Exclude_Billing,
                Is_Exclude_Eor,
                Sort_Order,
                Rev_Gl_Acct,
                Exp_Gl_Acct,
                Lia_Gl_Acct,
                Mastertax_Code,
                Wage_Base_Type,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                country
            )
        VALUES
            (
                '80-000-0000-FIT-000', 'CANADA FEDERAL TAX', @max_symmetry_id + 1, NULL, NULL, NULL, '', 0, 1, 0, 0, 1,
                0, 0, 1, @max_Sort_Order + 1, '4210-00-00', '5510-00-00', '2460-CN-00', 'Canada', NULL, 0, 0,
                GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '81-000-0000-PIT-000', 'CANADA- ALBERTA PROVINCIAL TAX', @max_symmetry_id + 2, 'FICA', 'FICA', 'FICA',
                'AB', 0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 2, '4250-00-00', '5610-00-00', '2460-AB-00', 'Alberta',
                NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '82-000-0000-PIT-000', 'CANADA- BRITISH COLUMBIA PROVINCIAL TAX', @max_symmetry_id + 3, 'FUI', 'FUI',
                'FUI', 'BC', 0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 3, '4250-00-00', '5610-00-00', '2460-BC-00',
                'British Columbia', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '83-000-0000-PIT-000', 'CANADA- MANITOBA PROVINCIAL TAX', @max_symmetry_id + 4, 'MED', 'MED', 'MED',
                'MB', 0, 1, 0, 0, 1, 0, 0, 0, @max_Sort_Order + 4, '4250-00-00', '5610-00-00', '2460-MB-00',
                'Manitoba', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '84-000-0000-PIT-000', 'CANADA- NEW BRUNSWICK PROVINCIAL TAX', @max_symmetry_id + 5, NULL, NULL, NULL,
                'NB', 0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 5, '4250-00-00', '5610-00-00', '2460-NB-00',
                'New Brunswick', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '85-000-0000-PIT-000', 'CANADA- NEWFOUNDLAND AND LABRADOR PROVINCIAL TAX', @max_symmetry_id + 6, NULL,
                NULL, NULL, 'NL', 0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 6, '4250-00-00', '5610-00-00',
                '2460-NL-00', 'Newfoundland And Labrador', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '86-000-0000-PIT-000', 'CANADA- NORTHWEST TERRITORIES PROVINCIAL TAX', @max_symmetry_id + 7, NULL,
                NULL, NULL, 'NT', 0, 1, 0, 0, 1, 0, 0, 0, @max_Sort_Order + 7, '4250-00-00', '5610-00-00',
                '2460-NT-00', 'Northwest Territories', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '87-000-0000-PIT-000', 'CANADA- NOVA SCOTIA PROVINCIAL TAX', @max_symmetry_id + 8, NULL, NULL, NULL,
                'NS', 0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 8, '4250-00-00', '5610-00-00', '2460-NS-00',
                'Nova Scotia', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '88-000-0000-PIT-000', 'CANADA- NUNAVUT PROVINCIAL TAX', @max_symmetry_id + 9, NULL, NULL, NULL, 'NU',
                0, 1, 0, 0, 1, 0, 0, 0, @max_Sort_Order + 9, '4250-00-00', '5610-00-00', '2460-NV-00', 'Nunavut', NULL,
                0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '89-000-0000-PIT-000', 'CANADA- ONTARIO PROVINCIAL TAX', @max_symmetry_id + 10, NULL, NULL, NULL, 'ON',
                0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 10, '4250-00-00', '5610-00-00', '2460-ON-00', 'Ontario',
                NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '90-000-0000-PIT-000', 'CANADA- PRINCE EDWARD ISLAND PROVINCIAL TAX', @max_symmetry_id + 11, NULL,
                NULL, NULL, 'PE', 0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 11, '4250-00-00', '5610-00-00',
                '2460-PE-00', 'Prince Edward Island', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '91-000-0000-PIT-000', 'CANADA- QUEBEC PROVINCIAL TAX', @max_symmetry_id + 12, NULL, NULL, NULL, 'QC',
                0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 12, '4250-00-00', '5610-00-00', '2460-QC-00', 'Quebec', NULL,
                0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '92-000-0000-PIT-000', 'CANADA- SASKATCHEWAN PROVINCIAL TAX', @max_symmetry_id + 13, 'FUI', 'FUI',
                'FUI', 'SK', 0, 1, 0, 0, 0, 0, 0, 0, @max_Sort_Order + 13, '4250-00-00', '5610-00-00', '2460-SK-00',
                'Saskatchewan', NULL, 0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            ),
            (
                '93-000-0000-PIT-000', 'CANADA- YUKON PROVINCIAL TAX', @max_symmetry_id + 14, NULL, NULL, NULL, 'YT',
                0, 1, 0, 0, 1, 1, 0, 0, @max_Sort_Order + 14, '4250-00-00', '5610-00-00', '2460-YU-00', 'Yukon', NULL,
                0, 0, GETDATE(), GETDATE(), 10347, 'CA'
            );
    END;
ELSE
    BEGIN
        SELECT
            'Already exists';
    END;