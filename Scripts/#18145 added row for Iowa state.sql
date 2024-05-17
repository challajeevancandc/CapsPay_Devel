INSERT INTO CapsPay.Symmetry_Taxes_State_Parms (stateabbrev,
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
                                                uTaxID,
                                                Is_Deleted,
                                                regexoverride,
                                                datatype,
                                                isoptional,
                                                originalstatemiscparm)
VALUES ('IA', '19', 'Spouse', 'SPOUSE', '^(TRUE|FALSE)$', 2, 0, 'True or False', '', N'2010-01-01', N'2099-12-31',
        NULL, 'FALSE', 99, 'True or False', 0, NULL, 0, 'NULL', 1, 0, 0);

UPDATE CapsPay.Symmetry_Taxes_State_Parms
   SET regex = '^(O|H|M)$',
       regexdescription = 'O-other, H-head of household, or M-married filling jointly',
       listvalues = 'O=Other, H=Head Of Household, M=Married Filling Jointly',
       defaultvalue = 'O',
       helptext = 'O-other, H-head of household, or M-married filling jointly'
 WHERE stateabbrev = 'IA'
   AND id          = 30;

   UPDATE CapsPay.Symmetry_Taxes_State_Parms
   SET description = 'Spouse Works',
   internalparmname = 'SPOUSEWORKS'
WHERE stateabbrev = 'IA'
   AND id          = 310;