SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_Symmetry_Taxes_Tax_Locals] 
   @P_Invoice_Group_Id BIGINT
AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN TRY
DECLARE @json VARCHAR(max)=
(
SELECT  Input_Json FROM CapsPay.Symmetry_Tables WHERE Table_Name='Symmetry_Taxes_Tax_Locals'
)

DROP TABLE IF EXISTS #tmp_tax_info
SELECT id ,
taxID ,
uTaxID ,
resrate ,
nonresrate ,
credit,
ratetype,
taxlimit,
taxLimitPeriod,
minimumtax,
minimumwage,
base,
exemptionAmt,
flags,
taxInstallationDate,
taxEffectiveDate,
lua,
isEnabled,
benefit125,
benefitHSA,
benefitFSA,
benefit401K,
benefit403B,
benefit457,
benefitSimpleIRA,
employer125 ,
employerHSA ,
employerFSA ,
employer401K,
employer403B,
employer457 ,
employerSimpleIRA,
benefitFSADC,
benefitRoth401K ,
benefitRoth403B,
benefitRoth457,
employerFSADC,
employerRoth401K,
employerRoth403B,
employerRoth457 
INTO #tmp_tax_info
FROM 
OPENJSON(@json)
WITH
(
id int					   '$.id',
uTaxID varchar (30) 	   '$.uTaxID',
resrate float			   '$.resrate',
nonresrate float 		   '$.nonresrate',
credit float			   '$.credit',
ratetype smallint		   '$.ratetype',
taxlimit float			   '$.taxlimit',
taxLimitPeriod smallint	   '$.taxLimitPeriod',
minimumtax float		   '$.minimumtax',
minimumwage float		   '$.minimumwage',
base float				   '$.base',
exemptionAmt float		   '$.exemptionAmt',
flags int				   '$.flags',
taxInstallationDate date   '$.taxInstallationDate',
taxEffectiveDate date	   '$.taxEffectiveDate',
lua text				   '$.lua',
isEnabled bit			   '$.isEnabled',
benefit125 bit			   '$.benefit125',
benefitHSA bit			   '$.benefitHSA',
benefitFSA bit			   '$.benefitFSA',
benefit401K bit			   '$.benefit401K',
benefit403B bit			   '$.benefit403B',
benefit457 bit			   '$.benefit457',
benefitSimpleIRA bit	   '$.benefitSimpleIRA',
employer125 bit			   '$.employer125',
employerHSA bit			   '$.employerHSA',
employerFSA bit			   '$.employerFSA',
employer401K bit		   '$.employer401K',
employer403B bit		   '$.employer403B',
employer457 bit 		   '$.employer457',
employerSimpleIRA bit	   '$.employerSimpleIRA',
benefitFSADC bit		   '$.benefitFSADC',
benefitRoth401K bit		   '$.benefitRoth401K',
benefitRoth403B bit		   '$.benefitRoth403B',
base bit		           '$.benefitRoth457',
employerFSADC bit		   '$.employerFSADC',
employerRoth401K bit	   '$.employerRoth401K',
employerRoth403B bit	   '$.employerRoth403B',
employerRoth457 bit        '$.employerRoth457',
)

 MERGE CapsPay.Symmetry_Taxes_Tax_Locals AS [Target]
    USING #tmp_tax_info	AS Source
    ON Source.id = [Target].id
    
    -- For Inserts
    WHEN NOT MATCHED BY Target THEN
        INSERT (id ,
				taxID ,
				uTaxID ,
				resrate ,
				nonresrate ,
				credit,
				ratetype,
				taxlimit,
				taxLimitPeriod,
				minimumtax,
				minimumwage,
				base,
				exemptionAmt,
				flags,
				taxInstallationDate,
				taxEffectiveDate,
				lua,
				isEnabled,
				benefit125,
				benefitHSA,
				benefitFSA,
				benefit401K,
				benefit403B,
				benefit457,
				benefitSimpleIRA,
				employer125 ,
				employerHSA ,
				employerFSA ,
				employer401K,
				employer403B,
				employer457 ,
				employerSimpleIRA,
				benefitFSADC,
				benefitRoth401K ,
				benefitRoth403B,
				benefitRoth457,
				employerFSADC,
				employerRoth401K,
				employerRoth403B,
				employerRoth457 ) 
        VALUES (
		     Source.id ,
             Source.taxID ,
             Source.uTaxID ,
             Source.resrate ,
             Source.nonresrate ,
             Source.credit,
             Source.ratetype,
             Source.taxlimit,
             Source.taxLimitPeriod,
             Source.minimumtax,
             Source.minimumwage,
             Source.base,
             Source.exemptionAmt,
             Source.flags,
             Source.taxInstallationDate,
             Source.taxEffectiveDate,
             Source.lua,
             Source.isEnabled,
             Source.benefit125,
             Source.benefitHSA,
             Source.benefitFSA,
             Source.benefit401K,
             Source.benefit403B,
             Source.benefit457,
             Source.benefitSimpleIRA,
             Source.employer125 ,
             Source.employerHSA ,
             Source.employerFSA ,
             Source.employer401K,
             Source.employer403B,
             Source.employer457 ,
             Source.employerSimpleIRA,
             Source.benefitFSADC,
             Source.benefitRoth401K ,
             Source.benefitRoth403B,
             Source.benefitRoth457,
             Source.employerFSADC,
             Source.employerRoth401K,
             Source.employerRoth403B,
             Source.employerRoth457 )
    
    -- For Updates
    WHEN MATCHED THEN UPDATE SET
             Target.id                                =Source.id ,
             Target.taxID                             =Source.taxID ,
             Target.uTaxID                            =Source.uTaxID ,
             Target.resrate                           =Source.resrate ,
             Target.nonresrate                        =Source.nonresrate ,
             Target.credit                            =Source.credit,
             Target.ratetype                          =Source.ratetype,
             Target.taxlimit                          =Source.taxlimit,
             Target.taxLimitPeriod                    =Source.taxLimitPeriod,
             Target.minimumtax                        =Source.minimumtax,
             Target.minimumwage                       =Source.minimumwage,
             Target.base                              =Source.base,
             Target.exemptionAmt                      =Source.exemptionAmt,
             Target.flags                             =Source.flags,
             Target.taxInstallationDate               =Source.taxInstallationDate,
             Target.taxEffectiveDate                  =Source.taxEffectiveDate,
             Target.lua                               =Source.lua,
             Target.isEnabled                         =Source.isEnabled,
             Target.benefit125                        =Source.benefit125,
             Target.benefitHSA                        =Source.benefitHSA,
             Target.benefitFSA                        =Source.benefitFSA,
             Target.benefit401K                       =Source.benefit401K,
             Target.benefit403B                       =Source.benefit403B,
             Target.benefit457                        =Source.benefit457,
             Target.benefitSimpleIRA                  =Source.benefitSimpleIRA,
             Target.employer125                       =Source.employer125 ,
             Target.employerHSA                       =Source.employerHSA ,
             Target.employerFSA                       =Source.employerFSA ,
             Target.employer401K                      =Source.employer401K,
             Target.employer403B                      =Source.employer403B,
             Target.employer457                       =Source.employer457 ,
             Target.benefitFSADC                      =Source.benefitFSADC,
             Target.employerSimpleIRA                 =Source.employerSimpleIRA,
             Target.benefitRoth401K                   =Source.benefitRoth401K ,
             Target.benefitRoth403B                   =Source.benefitRoth403B,
             Target.benefitRoth457                    =Source.benefitRoth457,
             Target.employerFSADC                     =Source.employerFSADC,
             Target.employerRoth401K                  =Source.employerRoth401K,
             Target.employerRoth403B                  =Source.employerRoth403B,
             Target.employerRoth457                   =Source.employerRoth457 ;


    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
	
END;
 
GO
