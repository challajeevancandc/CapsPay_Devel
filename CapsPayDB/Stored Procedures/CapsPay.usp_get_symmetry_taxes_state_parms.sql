
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_symmetry_taxes_state_parms] 
   @P_Invoice_Group_Id BIGINT
AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN TRY
DECLARE @json VARCHAR(max)=
(
SELECT  Input_Json FROM CapsPay.Symmetry_Tables WHERE Table_Name='symmetry_taxes_state_parms'
)

DROP TABLE IF EXISTS #tmp_jurisdiction_parms
SELECT 
stateabbrev ,
stateno, 
description, 
internalparmname,
regex,  
regextype,
internaluseonly,
regexdescription,
certificatelineno,
taxactivationdate,
taxterminationdate,
listvalues,
defaultvalue,
sortorder,
helptext,
--Is_Current_State_W4,
uTaxID		
INTO #tmp_jurisdiction_parms
 FROM 
 OPENJSON(@json)
 WITH
 (
stateabbrev varchar (10) 		  '$.stateAbbrev',
stateno char (2) 				  '$.stateNo',
description varchar (128)  		  '$.description',
internalparmname varchar (128) 	  '$.internalParmName',
regex varchar (512)  			  '$.regex',
regextype smallint				  '$.regexType',
internaluseonly smallint 		  '$.internalUseOnly',
regexdescription varchar (512) 	  '$.regexDescription',
certificatelineno varchar (128)	  '$.certificateLineNo',
taxactivationdate date 			  '$.taxEffectiveDate',
taxterminationdate date 		  '$.taxTerminationDate',
listvalues varchar (5000)		  '$.listValues',
defaultvalue varchar (30) 		  '$.defaultValue',
sortorder smallint				  '$.sortOrder',
helptext varchar (256)			  '$.helpText',
--Is_Current_State_W4 bit			  '$.',
uTaxID varchar (50)			      '$.uTaxID'
 )

 MERGE CapsPay.symmetry_taxes_state_parms AS [Target]
    USING #tmp_jurisdiction_parms	AS Source
    ON Source.id = [Target].id
    
    -- For Inserts
    WHEN NOT MATCHED BY Target THEN
        INSERT (stateabbrev ,
                stateno, 
                description, 
                internalparmname,
                regex,  
                regextype,
                internaluseonly,
                regexdescription,
                certificatelineno,
                taxactivationdate,
                taxterminationdate,
                listvalues,
                defaultvalue,
                sortorder,
                helptext,
                Is_Current_State_W4,
                uTaxID	) 
        VALUES (
		     Source.stateabbrev ,
             Source.stateno, 
             Source.description, 
             Source.internalparmname,
             Source.regex,  
             Source.regextype,
             Source.internaluseonly,
             Source.regexdescription,
             Source.certificatelineno,
             Source.taxactivationdate,
             Source.taxterminationdate,
             Source.listvalues,
             Source.defaultvalue,
             Source.sortorder,
             Source.helptext,
             Source.Is_Current_State_W4,
             Source.uTaxID	)
    
    -- For Updates
    WHEN MATCHED THEN UPDATE SET
             Target.stateabbrev                 =Source.stateabbrev ,
             Target.stateno                     =Source.stateno, 
             Target.description                 =Source.description, 
             Target.internalparmname            =Source.internalparmname,
             Target.regex                       =Source.regex,  
             Target.regextype                   =Source.regextype,
             Target.internaluseonly             =Source.internaluseonly,
             Target.regexdescription            =Source.regexdescription,
             Target.certificatelineno           =Source.certificatelineno,
             Target.taxactivationdate           =Source.taxactivationdate,
             Target.taxterminationdate          =Source.taxterminationdate,
             Target.listvalues                  =Source.listvalues,
             Target. defaultvalue               =Source.defaultvalue,
             Target.sortorder                   =Source.sortorder,
             Target.helptext                    =Source.helptext,
             Target.Is_Current_State_W4         =Source.Is_Current_State_W4,
             Target.uTaxID                      =Source.uTaxID


			 	
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
	
END;
 
GO