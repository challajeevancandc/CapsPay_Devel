unit STE;

{*
	Delphi/Free Pascal Symmetry Tax Engine Library Unit
	Copyright (C) 2005-2025, Symmetry Software
	Version 1.34.0

Sample Program illustrating how to pass parameters into the STE

PROGRAM stetest;

uses
  SysUtils, STE;

VAR
  steHandle: Pointer;
  steVersion: packed array[0..255] of AnsiChar;
  uTaxID:  packed array[0..255] of AnsiChar;
  description: packed array[0..255] of AnsiChar;
  taxLimitPeriod:  packed array[0..255] of AnsiChar;
  federalTaxID: PAnsiChar;
  S: AnsiString;
  medicareTax: double;
  isResident: Integer;
  rate: double;
  wageBase: double;
  taxLimitAmount: double;
  isEmployerTax: Integer;
  more: Word;

BEGIN
    steHandle := ste_init('/opt/symmetry-tax-engine/');
    IF steHandle <> nil THEN BEGIN
      federalTaxID := '00-000-0000';
      ste_clear_calculations(steHandle);
      ste_version(steHandle, steVersion);
      S := strpas(steVersion);
      ste_clear_settings(steHandle);
      ste_set_payroll_run_parameters(steHandle, '2023-01-01', 24, 1);
      ste_set_wages(steHandle, federalTaxID, 1, 40.0, 3000.0, 0.0, 0.0, 0.0);
      ste_set_medicare(steHandle, 0, 0.0);
      ste_calculate(steHandle);
      medicareTax := ste_get_medicare(steHandle); // Value should be 43.5
      Writeln(medicareTax:0:2);
      Writeln ('S : ',S);
      ste_set_tax_list(steHandle, federalTaxID, 1, nil, nil);
      ste_set_tax_list(steHandle, '54-039-1558347', 1, nil, nil);
      ste_set_tax_list(steHandle, '42-015-1213646', 0, '1215992', '080503');
      REPEAT
            more := ste_get_tax_list(steHandle, uTaxID, isResident, description, rate, wageBase, taxLimitAmount, taxLimitPeriod, isEmployerTax );
            IF more = 1 THEN BEGIN
              Writeln('uTaxID : ', strpas(uTaxID));
            END;
      UNTIL more = 0;
      ste_quit(steHandle);
    END;
END.

*}

interface
	{$IFDEF FPC}
		{$MODE DELPHI}
		{$IFDEF MSWINDOWS}	{$linklib 'ste.dll'}	{$UNDEF USE_CDECL}		{$ENDIF}
		{$IFDEF LINUX}		{$linklib 'ste'} 		{$DEFINE USE_CDECL}		{$ENDIF}
		{$IFDEF DARWIN}		{$linklib 'ste'}        {$DEFINE USE_CDECL}		{$ENDIF}

		uses
			ctypes;
	{$ENDIF}

const
	{$IFDEF DCC}
		{$IFDEF MSWINDOWS}	stelib = 'ste.dll';		{$UNDEF USE_CDECL} 	{$ENDIF}
		{$IFDEF LINUX}		stelib = 'libste.so';	{$DEFINE USE_CDECL}	{$ENDIF}
		{$IFDEF MACOS}		stelib = 'libste.dylib';{$DEFINE USE_CDECL}	{$ENDIF}
	{$ENDIF}

	ste_GNIS_zipcode 					= 1;
	ste_GNIS_city						= 2;
	ste_GNIS_county						= 3;
	ste_GNIS_state 						= 4;
	ste_GNIS_municipality				= 5;
	ste_GNIS_schoolDistrict				= 6;
	ste_GNIS_steLocationCode 			= 7;
	ste_GNIS_statezips 					= 8;

	ste_WAGE_Regular					= 1;
	ste_WAGE_Supplemental				= 2;
	ste_WAGE_PreviousPeriod				= 3;
	ste_WAGE_PreviousPeriodSupplemental	= 4;
	ste_WAGE_Combined					= 5;
	ste_WAGE_CAN_LumpSum				= 6;
	ste_WAGE_CAN_Bonus					= 7;
	ste_WAGE_FUTA_GrossWages			= 8;
	ste_WAGE_SUTA_GrossWages			= 9;
	ste_WAGE_SUTA_Previous_State		= 10;
	ste_WAGE_SUTA_Predecessor			= 11;
	ste_WAGE_EI							= 12;
	ste_WAGE_EI_bonus					= 13;
	ste_WAGE_CPP						= 14;
	ste_WAGE_CPP_bonus					= 15;
	ste_WAGE_QPP						= 16;
	ste_WAGE_QPP_bonus					= 17;
	ste_WAGE_Pension_Income				= 18;
	ste_WAGE_Quebec_Single_Payment		= 19;
	ste_WAGE_QPIP						= 20;
	ste_WAGE_TIPS						= 21;
	ste_WAGE_RUIA_Compensation			= 22;
	ste_WAGE_Commission					= 24;
	ste_WAGE_Workers_Compensation		= 25;
	ste_WAGE_Group_Benefits				= 26;
	ste_WAGE_Health_Service_Fund		= 27;
	ste_WAGE_Overtime					= 28;
	ste_WAGE_QPIP_bonus					= 29;
	ste_WAGE_Quebec_Labour_Standards	= 30;
	ste_WAGE_Minister_Housing_Allowance	= 31;

	ste_CALC_Method_Annualized			= 1;
	ste_CALC_Method_Cumulative			= 2;
	ste_CALC_Method_Flat				= 3;
	ste_CALC_Method_CurrentAggregation	= 4;
	ste_CALC_Method_PreviousAggregation	= 5;
	ste_CALC_Method_Daily				= 6;
	ste_CALC_Method_None                = 7;
	ste_CALC_Method_Combined            = 8;
	ste_CALC_Method_EMST_FULL           = 1;
	ste_CALC_Method_EMST_SPREAD         = 2;

	ste_FED_Single						= 1;
	ste_FED_Married						= 2;
	ste_FED_Married_Use_Single_Rate		= 3;
	ste_FED_Nonresident_Alien           = 4;
	ste_FED_Head_Of_Household           = 5;

	ste_EIC_None						= 0;
	ste_EIC_Single						= 1;
	ste_EIC_Married_One_Certificate		= 2;
	ste_EIC_Married_Two_Certificates	= 3;

	ste_State_EIC_None					= 0;

	ste_STATE_NoRounding				= 0;
	ste_STATE_YesRounding				= 1;
	ste_STATE_DefaultRounding			= 2;

	ste_SUBJECT_WAGE_IMPACT_Employee_Pretax = 0;
	ste_SUBJECT_WAGE_IMPACT_Employer_Taxable = 1;
	ste_SUBJECT_WAGE_IMPACT_Employee_Pretax_Employer_Taxable = 2;

	ste_ROUNDING_No 					= 0;
	ste_ROUNDING_Yes 					= 1;
	ste_ROUNDING_Default 				= 2;

	ste_BENEFIT_125						= 1;
	ste_BENEFIT_401K					= 2;
	ste_BENEFIT_403B					= 3;
	ste_BENEFIT_457						= 4;
	ste_BENEFIT_Custom					= 5;
	ste_BENEFIT_Roth401K				= 6;
	ste_BENEFIT_Roth403B				= 7;
	ste_BENEFIT_FSA						= 8;
	ste_BENEFIT_HSA						= 9;
	ste_BENEFIT_SimpleIRA				= 10;
	ste_BENEFIT_Roth457					= 11;
	ste_BENEFIT_FSADependentCare		= 12;
	ste_BENEFIT_SimpleIRA_Nonelective	= 13;
	ste_BENEFIT_RothSimpleIRA			= 14;
	ste_BENEFIT_RothSimpleIRA_Nonelective	= 15;
	ste_BENEFIT_Starter401K 			= 16;			
	ste_BENEFIT_RothStarter401K 		= 17;

	ste_CNTY_KY_OLF                     = 1;
	ste_CNTY_KY_MENTAL_HEALTH           = 2;
	ste_CNTY_KY_SENIOR_CITIZEN          = 3;
	ste_CNTY_KY_TRANSIT                 = 4;
	ste_CNTY_KY_OLTS                    = 5;
	ste_CNTY_KY_TIF                     = 6;

	ste_OPTION_Auto_Adjust              = 1;
	ste_OPTION_Prorate                  = 2;
	ste_OPTION_Ohio_City_Credit         = 3;
	ste_OPTION_Custom_Wage_Type			= 4;
	ste_OPTION_State_Calc_Override		= 5;
	ste_OPTION_Logging_Level			= 6;
	ste_OPTION_Logfile_Directory		= 7;
	ste_OPTION_Logfile_Name				= 8;
	ste_OPTION_Logfile_Info				= 9;
	ste_OPTION_PA_Loal_Courtesy			= 10;
	ste_OPTION_SUTA_Total_Benefits		= 11;
	ste_OPTION_Benefit_Annual_Wage_Limit = 12;
	ste_OPTION_Imputed_Income_Type		= 13;
	ste_OPTION_Oregon_WC_Override		= 14;
	ste_OPTION_Act32_Tax_Distribution	= 15;
	ste_OPTION_Local_Courtesy_PA_EIT	= 16;
	ste_OPTION_Local_Courtesy_OH_City	= 17;
	ste_OPTION_Local_Courtesy_OH_School	= 18;
	ste_OPTION_Local_Courtesy_KY_OLTS	= 19;
	ste_OPTION_New_Mexico_WC_Override 	= 20;
	ste_OPTION_Non_Active_Taxes			= 21;
	ste_OPTION_PA_Low_Income_Exemption	= 22;
	ste_OPTION_HSA_Coverage				= 23;
	ste_OPTION_Zero_Wage_Amounts		= 24;
	ste_OPTION_Ohio_Muni_Res_Tax_Type 	= 25;
	ste_OPTION_Zero_Subject_Wage_Amounts = 26;
	ste_OPTION_Include_No_Tax_States	= 27;
	ste_OPTION_Deferred_FICA_2020		= 28;
	ste_OPTION_Include_Railroad_Taxes	= 29;
	ste_OPTION_FSADC_Filing_Status      = 30;
	ste_OPTION_ZERO_WAGES_ALLOWS_STATE_ADDITIONAL_WH = 31;
	ste_OPTION_OVERRIDE_RATES_FOR_PEO = 32;
	ste_OPTION_Simple_IRA_Zero_Employer_Contribution = 33;
	ste_OPTION_Use_Formal_Tax_Descriptions = 34;
	ste_OPTION_Use_Increased_FSADC_Limits = 35;
	ste_OPTION_Include_GTL_Income_In_FIT = 36;
	ste_OPTION_Supplemental_Tips = 37;
	ste_OPTION_Local_Courtesy_OH_City_Override_Nexus = 38;
	ste_OPTION_Simple_IRA_Employer_Auto_Adjust = 39;
	ste_OPTION_FUTA_SUTA_Limit_By_YTD_Wages = 40;
	ste_OPTION_Allow_Pre_2023_R5_YTD_Wage_Limiting = 41;
	ste_OPTION_Use_Increased_Simple_Ira_Limit = 42; 
	ste_OPTION_Use_Prorated_Benefits_For_Suta_Wages = 43;
	ste_OPTION_Use_2024_R5_TaxIdSearchString_Behavior = 44;
	ste_OPTION_Prevent_Negative_Ytd_Wage_Adustment = 45;
	ste_OPTION_Report_Subject_Wage_On_Wage_Base = 46;
	ste_OPTION_Allow_Non_Elective_Additional_Contribution = 47;
	ste_OPTION_Use_Higher_Benefit_Catch_Up_Limit = 48;
	ste_OPTION_Use_Wage_Defaulting = 49;
	ste_OPTION_Rothify_Benefit_Catchup = 50;
	ste_OPTION_Rothify_Benefit_Catchup_Method = 51;

	ste_CUSTOM_Regular_Wage 			= 1;
	ste_CUSTOM_Supplemental_Wage 		= 2;
	ste_CUSTOM_Imputed_Income 			= 3;
	ste_CUSTOM_Benefit 					= 4;
	ste_CUSTOM_Override_Rate 			= 5;
	ste_CUSTOM_Override_Wagebase 		= 6;
	ste_CUSTOM_Auto_Adjust 				= 7;
	ste_CUSTOM_Prorate 					= 8;

	ste_WEBSERVICE_STE_WS				= 1;
	ste_WEBSERVICE_STE_LOC_CODE			= 2;
	ste_WEBSERVICE_GOOGLE_GEOCODE		= 3;
	ste_WEBSERVICE_YAHOO_GEOCODE		= 4;
	ste_WEBSERVICE_BING_GEOCODE			= 5;

	ste_EMPLOYER_SDI_NEW_JERSEY			= 1;
	ste_EMPLOYER_SDI_PUERTO_RICO		= 2;

   	ste_TRANSIT_CANBY_TAX				= 1;
   	ste_TRANSIT_LANE_TAX				= 2;
   	ste_TRANSIT_TRIMET_EXCISE_TAX		= 3;
   	ste_TRANSIT_SANDY_TAX				= 4;
   	ste_TRANSIT_WILSONVILLE_TAX			= 5;
   	ste_TRANSIT_SOUTH_CLACKAMAS_TAX		= 6;

   	ste_EMPLOYER_NJ_NY_WATERFRONT_TAX					= 1;
   	ste_EMPLOYER_NEVADA_MBT_FINANCIAL_INSTITUTION_TAX	= 2;
   	ste_EMPLOYER_NEVADA_MBT_GENERAL_BUSINESS_TAX		= 3;
   	ste_EMPLOYER_ST_LOUIS_PAYROLL_EXPENSE_TAX			= 4;
   	ste_EMPLOYER_SAN_FRANCISCO_PAYROLL_EXPENSE_TAX		= 5;
	ste_EMPLOYER_PITTSBURGH_PAYROLL_TAX					= 6;
	ste_EMPLOYER_NEWARK_PAYROLL_TAX						= 7;
	ste_EMPLOYER_NEW_YORK_MCTMT							= 8;
	ste_EMPLOYER_JERSEY_CITY_TAX						= 9;
	ste_EMPLOYER_SEATTLE_PAYROLL_EXPENSE_TAX			= 10;
	ste_EMPLOYER_SCRANTON_PAYROLL_PREPARATION_TAX		= 11;
	ste_EMPLOYER_HAZLETON_PAYROLL_PREPARATION_TAX		= 12;
	ste_EMPLOYER_SEATTLE_SOCIAL_HOUSING_TAX			    = 13;

type
	{$IFDEF DCC}
		cuint16 = Word;
		cint32 = LongInt;
		{$IFDEF CPUX64}
		csize_t = UInt64;
		{$ELSE}
		csize_t = Cardinal;
		{$ENDIF}
	{$ENDIF}

	JEDD = (
	ste_JEDD_Bainbridge_Solon = 1,
	ste_JEDD_Bath_Akron_Fairlawn = 2,
	ste_JEDD_Beachwood_East = 3,
	ste_JEDD_Beachwood_West = 4,
	ste_JEDD_Brimfield_Kent = 5,
	ste_JEDD_Brimfield_Tallmadge = 6,
	ste_JEDD_Clayton = 7,
	ste_JEDD_Cleveland_Highland_Hills = 8,
	ste_JEDD_Cleveland_Warrensville_Heights = 9,
	ste_JEDD_Copley_Akron = 10,
	ste_JEDD_Coventry_Akron = 11,
	ste_JEDD_Dayton_Butler_Township = 12,
	ste_JEDD_Dayton_Miami_Township = 13,
	ste_JEDD_Elyria_Township_City_Of_Elyria = 14,
	ste_JEDD_Emerald_Park = 15,
	ste_JEDD_ETNA_JEDZ1_Etna_Corporate_Park = 16,
	ste_JEDD_ETNA_JEDZ2_South_Of_JEDZ1 = 17,
	ste_JEDD_Gateway = 18,
	ste_JEDD_Hamilton_Fairfield_Township = 19,
	ste_JEDD_Harrison_City_Harrison_Township = 20,
	ste_JEDD_IX_Center = 21,
	ste_JEDD_Kent_Franklin = 22,
	ste_JEDD_Lorain_Amherst_Township = 23,
	ste_JEDD_Macedonia_Northfield_Center_Township = 24,
	ste_JEDD_Middletown_Liberty_Township = 25,
	ste_JEDD_Milford_Union_Township = 26,
	ste_JEDD_Monclova_Maumee_Toledo = 27,
	ste_JEDD_Mount_Healthy_Springfield_Township_Hamilton_County = 28,
	ste_JEDD_North_Baltimore_Henry = 29,
	ste_JEDD_North_Pickaway_Cnty_Harrison_Twp_Vlgs_Of_Ashville_South_Bloomfield = 30,
	ste_JEDD_Olmstead = 31,
	ste_JEDD_Orange_Chagrin_Highlands = 32,
	ste_JEDD_Painesville_Concord = 33,
	ste_JEDD_Perry = 34,
	ste_JEDD_Perrysburg_Toledo = 35,
	ste_JEDD_Reminderville_Twinsburg_Township = 36,
	ste_JEDD_Reynoldsburg_Enterprise_Zone = 37,
	ste_JEDD_Rossford_Toledo = 38,
	ste_JEDD_Shaker_Square = 39,
	ste_JEDD_Springfield_Akron = 40,
	ste_JEDD_Springfield_Beckley_Municipal_Airpark = 41,
	ste_JEDD_West_Chester_1 = 42,
	ste_JEDD_Zanesville = 43,
	ste_JEDD_Youngstown_Gerard = 44,
	ste_JEDD_Medina_Montville = 45,
	ste_JEDD_Defiance = 46,
	ste_JEDD_Butler_Vandalia = 47,
	ste_JEDD_Coshocton = 48,
	ste_JEDD_ETNA_Newark = 49,
	ste_JEDD_Hamilton_Indian_Springs_1 = 50,
	ste_JEDD_Hamilton_Indian_Springs_2 = 51,
	ste_JEDD_Prairie_Obetz = 52,
	ste_JEDD_Prairie_Township = 54,
	ste_JEDD_Blendon_Westerville_JEDZ = 55,
	ste_JEDD_Sycamore_Kenwood_Southwest = 56,
	ste_JEDD_Sycamore_Kenwood_Central = 57,
	ste_JEDD_Sycamore_Kenwood_East = 58,
	ste_JEDD_Butler_Stone_Springs = 59,
	ste_JEDD_Boston_Township_Peninsula = 60,
	ste_JEDD_Eaton = 61,
	ste_JEDD_Pataskala = 62,
	ste_JEDD_Columbia_Township = 63,
	ste_JEDD_Austin_Center = 64,
	ste_JEDD_Dayton_Mall_Miami_Township = 65,
	ste_JEDD_Sycamore_Kenwood_Northwest = 66,
	ste_JEDD_Clinton_Grandview_Heights = 67,
	ste_JEDD_Springfield_Township_JEDZ = 68,
	ste_JEDD_Rush_Township_Uhrichsville_JEDD = 69,
	ste_JEDD_Milford_II = 70,
	ste_JEDD_Milford_III = 71,
	ste_JEDD_Milford_IV = 72,
	ste_JEDD_Green_Township_Cheviot_Western_Ridge = 73,
	ste_JEDD_Green_Township_Cheviot_District_II = 74,
	ste_JEDD_Green_Township_Cheviot_Mercy_West_District_III = 75,
	ste_JEDD_Holland_Springfield_Township = 76,
	ste_JEDD_Scioto_Township = 77,
	ste_JEDD_Navarre = 78,
	ste_JEDD_Toledo_Troy = 79,
	ste_JEDD_Xenia = 80,
	ste_JEDD_Geneva_I = 81,
	ste_JEDD_Geneva_II = 82,
	ste_JEDD_Geneva_III = 83,
	ste_JEDD_Medina_Lafayette = 84,
	ste_JEDD_Toledo_Airport = 85,
	ste_JEDD_Richfield = 86,
	ste_JEDD_Lebanon = 87,
	ste_JEDD_Hubbard = 88,
	ste_JEDD_Maumee = 89,
	ste_JEDD_Zanesville_Springfield = 90,
	ste_JEDD_Zanesville_Newton = 91,
	ste_JEDD_Walton_Sagamore = 92,
	ste_JEDD_Berkshire = 93,
	ste_JEDD_Ashtabula = 94,
	ste_JEDD_Saybrook_Depot_Road = 95,
	ste_JEDD_Saybrook_Route_20 = 96,
	ste_JEDD_Monclova_Whitehouse = 97,
	ste_JEDD_Whitehouse_Spencer = 98,
	ste_JEDD_Circleville = 99,
	ste_JEDD_Butler_Vandalia_JEDZ = 100,
	ste_JEDD_Barnesville_I = 101,
	ste_JEDD_Barnesville_II = 102,
	ste_JEDD_Harrison_Greene_Cheviot_IV = 103,
	ste_JEDD_Colerain_Township_Cheviot_Liberty_Health_Care = 104,
	ste_JEDD_Coshocton_Tuscarawas = 105,
	ste_JEDD_Cuyahoga_Boston = 106,
	ste_JEDD_Liberty_Center = 107,
	ste_JEDD_Chagrin_Highlands = 108,
	ste_JEDD_Green_Township_Cheviot_UDF_North_Bend_District_V = 109,
	ste_JEDD_Union_Township_Milford_V = 110,
	ste_JEDD_Jackson_Canton_FP = 111,
	ste_JEDD_Jackson_Canton_SM = 112,
	ste_JEDD_Jackson_Canton_TWR = 113,
	ste_JEDD_Lake_Township_Toledo = 114,
	ste_JEDD_Sylvania_Revenue_Sharing = 115,
	ste_JEDD_Oregon_Toledo_JEDZ = 116,
	ste_JEDD_Williamsburg = 117,
	ste_JEDD_Butler_County_Annex = 118,
	ste_JEDD_Etna_Reynoldsburg_I = 119,
	ste_JEDD_Etna_Reynoldsburg_II = 120,
	ste_JEDD_Etna_Reynoldsburg_III = 121,
	ste_JEDD_Milford_VI_JEDD = 122,
	ste_JEDD_Jackson_Canton_CD = 123,
	ste_JEDD_Green_Township_Cheviot_McAlisters_District_VI = 124,
	ste_JEDD_Etna_Reynoldsburg_IV = 125,
	ste_JEDD_Dorr_Street = 126,
	ste_JEDD_Madison_Township = 127,
	ste_JEDD_Jackson_Canton_TSG = 128,
	ste_JEDD_Jackson_Canton_TOC = 129,
	ste_JEDD_North_Baltimore_Henry_Township = 130,
	ste_JEDD_Sylvania_JEDD_I = 131,
	ste_JEDD_Norton_Barberton = 132,
	ste_JEDD_Milford_VII_JEDD = 133,
	ste_JEDD_Evans_Farm = 134,
	ste_JEDD_Lytle_Five_Points = 135,
	ste_JEDD_Turtlecreek_Monroe_Raceway = 136,
	ste_JEDD_Jefferson_Township_Whitehall = 137,
	ste_JEDD_Sharon_Township = 138,
	ste_JEDD_Etna_Reynoldsburg_VII = 139,
	ste_JEDD_Cleveland_Warrensville_Heights_Tremco = 140,
	ste_JEDD_Burton_Village_Burton_Township = 141,
	ste_JEDD_Hampton_Inn_VII = 142,
	ste_JEDD_Shalersville_Township = 143,
	ste_JEDD_Jefferson_Township_Washington_Court_House = 144,
	ste_JEDD_Berkshire_II = 145,
	ste_JEDD_Turtlecreek_Monroe_2022 = 146,
	ste_JEDD_Perry_Canton = 147,
	ste_JEDD_Deer_Park_Sycamore_Township = 148,
	ste_JEDD_Valley_View = 149,
	ste_JEDD_Jerome_Township = 150,
	ste_JEDD_FairfieldTownship = 151,
	ste_JEDD_Ravenna_Rootstown_Township = 152,
	ste_JEDD_East_Union_Twp_Apple_Creek = 153,
	ste_JEDD_East_Union_Twp_Apple_Creek_JEDD_II = 154,
	ste_JEDD_Violet_Township_Canal_Winchester = 155,
	ste_JEDD_Violet_Township_Lancaster = 156,
	ste_JEDD_Marengo_Bennington_Township = 157,
	ste_JEDD_Orange_Township = 158,
	ste_JEDD_Zanesville_Perry_Township = 159,
	ste_JEDD_Aurora_Bainbridge_Township = 160,
	ste_JEDD_Granville_Township = 161,
	ste_JEDD_Milford_VIII_JEDD  = 162,
	ste_JEDD_Union_Twp_Village_of_Batavia_JEDD_9_Tax = 163,
	ste_JEDD_Sycamore_Township_City_of_Montgomery_JEDD_Tax = 164,
	ste_JEDD_Coopers_Hawk_JEDD_Tax = 165,
	ste_JEDD_Union_Township = 166,
	ste_JEDD_Jersey_Township = 167

);

	ste_imputed = (
	ste_IMPUTED_INCOME_GTL = 1,
	ste_IMPUTED_INCOME_Custom = 2,
	ste_IMPUTED_INCOME_Domestic_Partner = 3
);

	suta_surcharge = (
	ste_SUTA_SURCHARGE_ALABAMA_EMPLOYMENT_SECURITY_ASSESSMENT = 1,
	ste_SUTA_SURCHARGE_ARIZONA_JOB_TRAINING_TAX = 3,
	ste_SUTA_SURCHARGE_CALIFORNIA_EMPLOYMENT_TRAINING_TAX = 4,
	ste_SUTA_SURCHARGE_COLORADO_SOLVENCY_SURCHARGE = 5,
	ste_SUTA_SURCHARGE_CONNECTICUT_FUND_SOLVENCY_TAX = 6,
	ste_SUTA_SURCHARGE_DELAWARE_SUPPLEMENTAL_ASSESSMENT = 7,
	ste_SUTA_SURCHARGE_DELAWARE_TRAINING_TAX = 8,
	ste_SUTA_SURCHARGE_DC_ADMINISTRATIVE_FUNDING_TAX = 9,
	ste_SUTA_SURCHARGE_DC_SOLVENCY_TAX = 10,
	ste_SUTA_SURCHARGE_GEORGIA_ADMINISTRATIVE_ASSESSMENT_TAX = 11,
	ste_SUTA_SURCHARGE_HAWAII_EMPLOYMENT_AND_TRAINING_TAX = 12,
	ste_SUTA_SURCHARGE_IDAHO_ADMINISTRATIVE_RESERVE = 13,
	ste_SUTA_SURCHARGE_INDIANA_SKILLS_TRAINING_ASSESSMENT = 15,
	ste_SUTA_SURCHARGE_KANSAS_SURCHARGE = 16,
	ste_SUTA_SURCHARGE_MASSACHUSETTS_STATE_HEALTH_INS_TAX = 17,
	ste_SUTA_SURCHARGE_MASSACHUSETTS_WORKFORCE_TRAINING_FUND = 18,
	ste_SUTA_SURCHARGE_MINNESOTA_WORKFORCE_ENHANCEMENT_FEE = 19,
	ste_SUTA_SURCHARGE_MISSISSIPPI_WORKFORCE_TRAINING_ENHANCEMENT = 20,
	ste_SUTA_SURCHARGE_MISSOURI_SURCHARGE = 21,
	ste_SUTA_SURCHARGE_MONTANA_ADMINISTRATIVE_FUND_TAX = 22,
	ste_SUTA_SURCHARGE_NEVADA_CAREER_ENHANCEMENT_PROGRAM = 23,
	ste_SUTA_SURCHARGE_NEW_HAMPSHIRE_ADMINISTRATIVE_CONTRIBUTION = 24,
	ste_SUTA_SURCHARGE_NEW_YORK_REEMPLOYMENT_FUND = 25,
	ste_SUTA_SURCHARGE_NEWYORK_SUBSIDIARY_TAX = 26,
	ste_SUTA_SURCHARGE_PENNSYLVANIA_ADDITIONAL_CONTRIBUTIONS_TAX = 28,
	ste_SUTA_SURCHARGE_PUERTO_RICO_SPECIAL_ASSESSMENT_TAX = 29,
	ste_SUTA_SURCHARGE_RHODE_ISLAND_JOB_DEVELOPMENT_FUND = 30,
	ste_SUTA_SURCHARGE_SOUTH_CAROLINA_SUI_ADMIN_CONTINGENCY_ASSESSMENT_TAX = 32,
	ste_SUTA_SURCHARGE_SOUTH_DAKOTA_SUTA_SURCHARGE_INVESTMENT_FEE_TAX = 33,
	ste_SUTA_SURCHARGE_TENNESEE_JOB_SKILLS_FEE = 34,
	ste_SUTA_SURCHARGE_TEXAS_REPLENISHMENT_TAX = 35,
	ste_SUTA_SURCHARGE_WASHINGTON_RATE_CLASS_1_THRU_19_EMPLOYMENT_ADMIN_FUND = 37,
	ste_SUTA_SURCHARGE_WASHINGTON_RATE_CLASS_20_EMPLOYMENT_ADMIN_FUND = 38,
	ste_SUTA_SURCHARGE_WESTVIRGINIA_SURTAX = 39,
	ste_SUTA_SURCHARGE_MAINE_CSSF = 41,
	ste_SUTA_SURCHARGE_MINNESOTA_ADDITIONAL_ASSESSMENT = 42,
	ste_SUTA_SURCHARGE_MINNESOTA_FEDERAL_LOAN_INTEREST_ASSESSMENT = 43,
	ste_SUTA_SURCHARGE_SOUTH_DAKOTA_TRUST_FUND_FEE = 44,
	ste_SUTA_SURCHARGE_MISSOURI_AUTOMATION_SURCHARGE = 45,
	ste_SUTA_SURCHARGE_IOWA_RESERVE_FUND = 46,
	ste_SUTA_SURCHARGE_IOWA_ADMINISTRATIVE_SURCHARGE = 47,
	ste_SUTA_SURCHARGE_NJ_WORKFORCE_SWF = 48,
	ste_SUTA_SURCHARGE_IDAHO_WORKFORCE_DEVELOPMENT = 49,
	ste_SUTA_SURCHARGE_NJ_HEALTH_CARE_SUBSIDY_FUND = 50,
	ste_SUTA_SURCHARGE_ARIZONA_SPECIAL_ASSESSMEN_TAX = 51,
	ste_SUTA_SURCHARGE_WASHINGTON_RATE_CLASS_1_40_EMPLOYMENT_ADMIN_FUND = 52,
	ste_SUTA_SURCHARGE_COLORADO_BOND_SURCHARGE = 53,
	ste_SUTA_SURCHARGE_KENTUCKY_EMPLOYMENT_TRAINING_SURCHARGE = 54,
	ste_SUTA_SURCHARGE_NEVADA_BOND_SURCHARGE = 55,
	ste_SUTA_SURCHARGE_MICHIGAN_OBLIGATION_ASSESSMENT = 56,
	ste_SUTA_SURCHARGE_OKLAHOMA_TECHNOLOGY_FUND = 57,
	ste_SUTA_SURCHARGE_SOUTH_DAKOTA_ADMINISTRATIVE_FEE = 58,
	ste_SUTA_SURCHARGE_KENTUCKY_SERVICE_CAPACITY_UPGRADE_FUND = 59,
	ste_SUTA_SURCHARGE_OREGON_SPECIAL_PAYROLL_TAX_OFFSET = 60,
	ste_SUTA_SURCHARGE_MAINE_UPAF = 61,
	ste_SUTA_SURCHARGE_MASSACHUSETTS_COVID_19_RECOVERY_ASSESSMENT = 62,
	ste_SUTA_SURCHARGE_COLORADO_SUPPORT_SURCHARGE = 63
);

{ exported functions }

function ste_init( steHomeDirectory: PAnsiChar): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_quit( ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_version( ste: Pointer; version: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_license_info( ste: Pointer; license: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ws_set_web_service(ste: Pointer; serviceNo: cint32; url: PAnsiChar; proxyURL: PAnsiChar; username: PAnsiChar; password: PAnsiChar; subAccount: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ws_get_location_code_v2(ste: Pointer; streetAddress: PAnsiChar; streetAddressSecondLine: PAnsiChar; city: PAnsiChar; state: PAnsiChar; zip: PAnsiChar; latitudeIN: PAnsiChar; longitudeIN: PAnsiChar; out httpStatus: cint32; latitudeOUT: PAnsiChar; longitudeOUT: PAnsiChar; addressNormalized: PAnsiChar; stateCode: PAnsiChar; stateName: PAnsiChar; stateAbbreviation: PAnsiChar; countyCode: PAnsiChar; countyName: PAnsiChar; cityCode: PAnsiChar; cityName: PAnsiChar; zipCode: PAnsiChar; municipalityCode: PAnsiChar; municipalityName: PAnsiChar; schoolCode: PAnsiChar; schoolName: PAnsiChar; transitDistrictCode: PAnsiChar; transitDistrictName: PAnsiChar; PSDcode: PAnsiChar; PSDrate: PAnsiChar; out isGeocoded: cint32; faultcode: PAnsiChar; faultstring: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ws_get_lcs_result_codes(ste: Pointer; resultCode: PAnsiChar; resultMessage: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_get_location_code_full(ste: Pointer; locationNameIN: PAnsiChar; streetAddressOneIN: PAnsiChar; streetAddressTwoIN: PAnsiChar; cityIN: PAnsiChar; stateIN: PAnsiChar; zipCodeIN: PAnsiChar; latitudeIN: PAnsiChar; longitudeIN: PAnsiChar; proxyUrl: PAnsiChar; out httpStatus: cint32; locationName: PAnsiChar; locationCode: PAnsiChar; locationCodeFull: PAnsiChar; latitudeOUT: PAnsiChar; longitudeOUT: PAnsiChar; streetAddressOne: PAnsiChar; streetAddressTwo: PAnsiChar; state: PAnsiChar; city: PAnsiChar; zipCode: PAnsiChar; psdCode: PAnsiChar; eitRate: PAnsiChar; errorCode: PAnsiChar; errorMessage: PAnsiChar; out isGeocoded: cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_result_jurisdictions(ste: Pointer; name: PAnsiChar; steCode: PAnsiChar; steCodeType: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_sls_result_messages(ste: Pointer; code: PAnsiChar; shortDescription: PAnsiChar; longDescription: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_pool_init(dirLocation: PAnsiChar; numInitialObjects: cint32; recycleTime: cint32; forceRecoverTime: cint32; maxObjects: cint32): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_pool_quit(stepool: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_pool_checkout(stepool: Pointer): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_pool_checkin(stepool: Pointer; ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_get_version_pool_list(steHomeDirectory: PAnsiChar): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_init_using_version( steHomeDirectory: PAnsiChar; version: PAnsiChar): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_version_pool_init(steHomeDirectory: PAnsiChar; recycleTime: cint32): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_version_pool_checkout(stepool: Pointer; version: PAnsiChar): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_version_pool_checkin(stepool: Pointer; ste: Pointer; version: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_version_pool_quit(stepool: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_objectpool_connect(dirLocation: PAnsiChar; numInitialObjects: cint32; recycleTime: cint32): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_objectpool_checkin(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_objectpool_checkout(): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_objectpool_quit(): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_get_errno(): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
procedure ste_set_errno(errnum: cuint16);{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_get_errno_ext( ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_strerror(errnum: cuint16): PAnsiChar;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_open_gnis_db( ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_close_gnis_db( ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_gnis_filter(ste: Pointer; zipCode: PAnsiChar; stateName: PAnsiChar; cityName: PAnsiChar; countyName: PAnsiChar; muniName: PAnsiChar; schoolName: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_gnis_match_count(ste: Pointer;  opcode: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_gnis_match_list(ste: Pointer;  opcode: cint32; value: PAnsiChar; gnisPartCode: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_gnis_isvalid_locationcode(ste: Pointer; locationCode: PAnsiChar; muniCode: PAnsiChar; schoolID: PAnsiChar ): cint32;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_payroll_run_parameters(ste: Pointer; payDate: PAnsiChar; payPeriodsPerYear: cuint16; payPeriodNumber: cuint16 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_option(ste: Pointer; optionNo: cint32; optionValue: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_option_flag(ste: Pointer; optionNo: cint32; flagValue: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
procedure ste_free_ptr( ptr: Pointer );{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_log_entry(ste: Pointer; logLevel: PAnsiChar; message: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_clear_calculations(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_clear_settings(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_wages(ste: Pointer; locationCode: PAnsiChar;  wageType: cuint16; hours: double; ctd: double; mtd: double; qtd: double; ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_wages(ste: Pointer; locationCode: PAnsiChar; wageType: cuint16; out hours: double; out ctd: double; out mtd: double; out qtd: double; out ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_override_subject_wages_ytd(ste: Pointer; uniqueTaxID: PAnsiChar; subjectWagesYTD: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_benefits(ste: Pointer; locationCode: PAnsiChar; benefitReferenceCode: PAnsiChar; benefitType: cuint16; wageType: cuint16; ctd: double; ytd: double; limit: double; percent: double; catchUp: cint32; employerContribution: double; employerContributionYTD: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_v2_benefits(ste: Pointer; benefitReferenceCode: PAnsiChar; benefitType: cuint16; allowSupplementalElection: cint32; prorateUsingStateWages: cint32; ctd: double; ytd: double; limit: double; percent: double; catchUp: cint32; employerContribution: double; employerContributionYTD: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_benefits_extended(ste: Pointer; locationCode: PAnsiChar; benefitReferenceCode: PAnsiChar; benefitType: cuint16; wageType: cuint16; ctd: double; ytd: double; limit: double; percent: double; catchUp: cint32; employerContribution: double; employerContributionYTD: double; employerContributionPercent: double; catchUpOverride: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_v2_benefits_extended(ste: Pointer; benefitReferenceCode: PAnsiChar; benefitType: cuint16; allowSupplementalElection: cint32; prorateUsingStateWages: cint32; ctd: double; ytd: double; limit: double; percent: double; catchUp: cint32; employerContribution: double; employerContributionYTD: double; employerContributionPercent: double; catchUpOverride: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_benefits_full(ste: Pointer; benefitReferenceCode: PAnsiChar; benefitType: cuint16; allowSupplementalElection: cint32; prorateUsingStateWages: cint32; ctd: double; qtd: double; ytd: double; limit: double; percent: double; catchUp: cint32; employerContribution: double; employerContributionQTD: double; employerContributionYTD: double; employerContributionPercent: double; catchUpOverride: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefits(ste: Pointer; locationCode: PAnsiChar; benefitReferenceCode: PAnsiChar; out benefitType: cuint16; out wageType: cuint16; out ctd: double; out ytd: double; out limit: double; out benefitAmt: double; out percent: double; out catchUp: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_get_benefits_extended(ste: Pointer; locationCode: PAnsiChar; benefitReferenceCode: PAnsiChar; out benefitType: cuint16; out wageType: cuint16; out ctd: double; out ytd: double; out limit: double; out benefitAmt: double; out percent: double; out catchUp: cint32; out employerContribution: double; out employerContributionYTD: double; out benefitEmployerAmt: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_get_benefits_full(ste: Pointer; benefitReferenceCode: PAnsiChar; out benefitType: cuint16; out allowSupplementalElection: cint32; out prorateUsingStateWages: cint32; out ctd: double; out qtd: double; out ytd: double; out limit: double; out benefitAmt: double; out percent: double; out catchUp: cint32; out employerContribution: double; out employerContributionQTD: double; out employerContributionYTD: double; out benefitEmployerAmt: double; out employerContributionPercent: double; out catchUpOverride: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefit_info(ste: Pointer; locationCode: PAnsiChar; out limitAmt: double; out combinedLimit: double; out catchUpAmt: double; out annualWageLimit: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefit_info_extended(ste: Pointer; benefitType: cuint16; out benefitInfoJsonString: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_v2_benefits_list(ste: Pointer; out benefitType: cuint16; benefitReferenceCode: PAnsiChar; out allowSupplementalElection: cint32; out prorateUsingStateWages: cint32; out ctd: double; out ytd: double; out limit: double; out percent: double; out catchUp: cint32; out calculatedAmt: double; out employerCalculatedAmt: double; out employerContribution: double; out employerContributionYTD: double; out employerContributionPercent: double; out catchUpOverride: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefits_list_full(ste: Pointer; out benefitType: cuint16; benefitReferenceCode: PAnsiChar; out allowSupplementalElection: cint32; out prorateUsingStateWages: cint32; out ctd: double; out qtd: double; out ytd: double; out limit: double; out percent: double; out catchUp: cint32; out calculatedAmt: double; out employerCalculatedAmt: double; out employerContribution: double; out employerContributionQTD: double; out employerContributionYTD: double; out employerContributionPercent: double; out catchUpOverride: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_state_rounding_info(ste: Pointer; locationCode: PAnsiChar; out mandatoryRounding: cint32; out suggestedRounding: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_benefit(ste: Pointer; locationCode: PAnsiChar; benefitReferenceCode: PAnsiChar; benefitType: cuint16; pretaxFICA: cint32; pretaxMedicare: cint32; pretaxFederal: cint32; pretaxState: cint32; pretaxLocal: cint32; pretaxSDI: cint32; pretaxSUI: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_custom_v2_benefit(ste: Pointer; benefitReferenceCode: PAnsiChar; benefitType: cuint16; pretaxFICA: cint32; pretaxMedicare: cint32; pretaxFederal: cint32; pretaxState: cint32; pretaxLocal: cint32; pretaxSDI: cint32; pretaxSUI: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom(ste : Pointer;  customType:cint32; description: PAnsiChar; key:cint32; isIncluded:cint32; regex:PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_prorate(ste : Pointer; key:cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_prorate_key(ste : Pointer; out key:cuint16): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_wage_type(ste: Pointer;  wageTypeReferenceCode: PAnsiChar; uniqueTaxIDSearchString: PAnsiChar; desiredWageType: cuint16; out wageType: cuint16): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_supplemental_wage_type(ste: Pointer;  wageTypeReferenceCode: PAnsiChar; uniqueTaxIDSearchString: PAnsiChar; desiredWageType: cuint16; out wageType: cuint16): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_benefit_type(ste: Pointer;  benefitReferenceCode: PAnsiChar; uniqueTaxIDSearchString: PAnsiChar; desiredBenefitType: cuint16; out benefitType: cuint16): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_benefit_type_ext(ste: Pointer;  benefitReferenceCode: PAnsiChar; uniqueTaxIDSearchString: PAnsiChar; desiredBenefitType: cuint16; subjectWageImpact: cuint16; out benefitType: cuint16): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_custom_wage_type_list(ste: Pointer; wageTypeReferenceCode: PAnsiChar; wageType: cuint16; uniqueTaxID: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_custom_supplemental_wage_type_list(ste: Pointer; wageTypeReferenceCode: PAnsiChar; wageType: cuint16; uniqueTaxID: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_custom_benefit_type_list(ste: Pointer; benefitReferenceCode: PAnsiChar; benefitType: cuint16; uniqueTaxID: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_imputed_income(ste: Pointer; locationCode: PAnsiChar; imputedIncomeReferenceCode: PAnsiChar; imputedIncomeType: cuint16; wageType: cuint16; ctd:double; ytd:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_imputed_income_full(ste: Pointer; locationCode: PAnsiChar; imputedIncomeReferenceCode: PAnsiChar; imputedIncomeType: cuint16; wageType: cuint16; ctd:double; qtd:double; ytd:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_imputed_income(ste: Pointer; locationCode: PAnsiChar; imputedIncomeReferenceCode: PAnsiChar;  out imputedIncomeType:cuint16; out wageType:cuint16; out ctd:double; out ytd:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_get_imputed_income_full(ste: Pointer; locationCode: PAnsiChar; imputedIncomeReferenceCode: PAnsiChar;  out imputedIncomeType:cuint16; out wageType:cuint16; out ctd:double; out qtd:double; out ytd:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_imputed_income(ste: Pointer; locationCode: PAnsiChar; imputedIncomeReferenceCode: PAnsiChar; desiredImputedIncomeType: cuint16; addFICA: cint32; addMedicare: cint32; addFederal: cint32; addState: cint32; addLocal: cint32; addSDI: cint32; addSUI: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_custom_imputed_income_type(ste: Pointer; imputedIncomeReferenceCode: PAnsiChar;  uniqueTaxIDSearchString: PAnsiChar;  desiredImputedIncomeType:cuint16; out imputedIncomeType:cuint16 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_custom_imputed_income_type_list(ste: Pointer; imputedIncomeReferenceCode: PAnsiChar; imputedIncomeType:cuint16; uniqueTaxID: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_calcmethod(ste: Pointer; locationCode: PAnsiChar; methodRegularWages: cuint16; methodSupplementalWages: cuint16 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_federal(ste: Pointer; exemptStatus:cint32; filingStatus: cuint16; numAllowances:cuint16; roundOption:cint32; additionalWH: double; ytd: double; mostRecentWH: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_pension(ste: Pointer; isPensionPayment:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_massachusetts_pension(ste: Pointer; ctd: double; ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_fica(ste: Pointer; exemptStatusEE: cint32; exemptStatusER: cint32; ytdEE: double; ytdER: double; autoAdjust: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_rrta(ste: Pointer; exemptStatusEE: cint32; exemptStatusER: cint32; ytdTier1_EE: double; ytdTier1_ER: double; ytdTier2_EE: double; ytdTier2_ER: double; autoAdjust: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_medicare(ste: Pointer; exemptStatus:cint32; ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_medicare_additional(ste: Pointer; ytdWH: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_eic(ste: Pointer; filingStatus: cuint16; ytd: double; filingJointly:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_state_eic(ste: Pointer; locationCode: PAnsiChar; filingStatus:cint32; numberDependents:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_state(ste: Pointer; locationCode: PAnsiChar; residentStateFlag:cint32; exemptFlag:cint32; roundingOption:cuint16; additionalWH:double; ytd:double; mostRecentWH: double; hasNonResCertificate:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_state_transit(ste : Pointer; locationCode: PAnsiChar; overrideRate:double; resident:cint32; courtesy:cint32; exempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_state_misc(ste: Pointer; locationCode: PAnsiChar; parmName: PAnsiChar; parmValue: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_state_misc_list(ste: Pointer; locationCode: PAnsiChar; stateAbbreviation: PAnsiChar; stateNo: PAnsiChar; parmName: PAnsiChar; description: PAnsiChar; regex: PAnsiChar; out regexType:cint32; regexDescription: PAnsiChar; certificateLineNo:PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_state_misc_list_ext(ste: Pointer; locationCode: PAnsiChar; stateAbbreviation: PAnsiChar; stateNo: PAnsiChar; parmName: PAnsiChar; description: PAnsiChar; regex: PAnsiChar; out regexType:cint32; regexDescription: PAnsiChar; certificateLineNo:PAnsiChar; listValues: PAnsiChar; defaultValue: PAnsiChar; helpText: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_supplemental_types(ste: Pointer; locationCode: PAnsiChar; stateAbbreviation: PAnsiChar; stateNo: PAnsiChar; types: PAnsiChar; rate: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_county(ste: Pointer; locationCode: PAnsiChar; isExempt:cint32; isResident:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ky_county(ste: Pointer; locationCode: PAnsiChar; taxSelector:cuint16; isExempt:cint32; isResident:cint32; ytdWH:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_city(ste: Pointer; locationCode: PAnsiChar; isExempt:cint32; isResident:cint32; exemptions:cuint16; periodWithheldAmt:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_wv_occupational_tax(ste: Pointer; locationCode: PAnsiChar; isExempt:cint32; isResident:cint32; exemptions:cuint16; periodWithheldAmt:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_jedd(ste: Pointer; locationCode: PAnsiChar; jeddTaxID:cint32; isExempt:cint32; isResident:cint32; exemptions:cuint16; periodWithheldAmt:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_schooldistrict(ste: Pointer; locationCode: PAnsiChar; municipalityCode: PAnsiChar; schoolID: PAnsiChar; isExempt:cint32; isResident:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_pa_eit(ste: Pointer; locationCode: PAnsiChar; municipalityCode: PAnsiChar; schoolID: PAnsiChar; isExempt:cint32; isResident:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_sdi(ste: Pointer; locationCode: PAnsiChar;  withheldYTD:double; periodWithheldAmt:double;  overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_sdi_ext(ste : Pointer; locationCode: PAnsiChar; premiumCost:double; withheldYTD:double; periodWithheldAmt:double;  overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_washington_industrial_sdi(ste: Pointer; locationCode: PAnsiChar; sdiReference: PAnsiChar;  hours:double; withheldYTD:double; periodWithheldAmt:double;  overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_fli(ste: Pointer; locationCode: PAnsiChar;  withheldYTD:double; overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_health_care_subsidy_fund(ste: Pointer; locationCode: PAnsiChar; withheldYTD:double; overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_sui(ste: Pointer; locationCode: PAnsiChar;  withheldYTD:double;  overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_workerscomp(ste: Pointer; locationCode: PAnsiChar;  withheldYTD:double;  periodWithheldAmt:double; overrideRate:double;  overrideWageBase:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_emst(ste: Pointer; locationCode: PAnsiChar; municipalityCode: PAnsiChar; schoolID: PAnsiChar; isExempt:cint32; isResident:cint32; method:cuint16; withheldYTD:double; isLastCheck:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_pa_emst(ste: Pointer; locationCode: PAnsiChar; municipalityCode: PAnsiChar; schoolID: PAnsiChar; isExempt:cint32; isResident:cint32; method:cuint16; municipalWithheldYTD:double; schoolWithheldYTD:double; isLastCheck:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_gross_up(ste: Pointer; netPay:double; regularWages:double; wageType: cuint16; hours:double; mtdWages:double; qtdWages:double; ytdWages:double; supplementalHours:double; supplementalMtdWages:double; supplementalQtdWages:double; supplementalYtdWages:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_gross_up(ste: Pointer; netPay:double; wageType: cuint16; hours:double; mtdWages:double; qtdWages:double; ytdWages:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_calculate( ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_federal(ste: Pointer; out fitCTD:double; out supplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_fica(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_rrta(ste: Pointer; out exemptStatusEE:cint32; out exemptStatusER:cint32; out ytdTier1_EE:double; out ytdTier1_ER:double; out ytdTier2_EE:double; out ytdTier2_ER:double; out autoAdjust:cint32; out tier1_EE:double; out tier1_ER:double; out tier2_EE:double; out tier2_ER:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_medicare(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_medicare_additional(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_eic(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_state_eic(ste: Pointer; locationCode:PAnsiChar):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_state(ste: Pointer; locationCode:PAnsiChar; out sitCTD:double; out supplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_state_transit(ste: Pointer; locationCode:PAnsiChar; out regular:double; out supplemental:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_county(ste: Pointer; locationCode:PAnsiChar; out countyCTD:double; out countySupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ky_county(ste: Pointer; locationCode:PAnsiChar; taxSelector:cuint16; out countyCTD:double; out countySupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_city(ste: Pointer; locationCode:PAnsiChar; out cityCTD:double; out citySupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_wv_occupational_tax(ste: Pointer; locationCode:PAnsiChar; out occupationalCTD:double; out occupationalSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_jedd(ste: Pointer; locationCode:PAnsiChar; jeddTaxID:cint32; out cityCTD:double; out citySupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_schooldistrict(ste: Pointer; locationCode:PAnsiChar; out schoolCTD:double; out schoolSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_pa_eit(ste: Pointer; locationCode:PAnsiChar; out taxRegWages_muni:double; out taxRegWages_school:double; out taxSupplemental_muni:double; out taxSupplemental_school:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_sdi(ste: Pointer; locationCode:PAnsiChar; out sdiCTD:double; out sdiSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_washington_industrial_sdi(ste: Pointer; locationCode:PAnsiChar; sdiReference:PAnsiChar; out sdiCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_fli(ste: Pointer; locationCode:PAnsiChar; out fliCTD:double; out fliSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_health_care_subsidy_fund(ste: Pointer; locationCode:PAnsiChar; out healthcareCTD:double; out healthcareSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_sui(ste: Pointer; locationCode:PAnsiChar; out sdiCTD:double; out sdiSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_workerscomp(ste: Pointer; locationCode:PAnsiChar; out sdiCTD:double; out sdiSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_mariana_wst(ste: Pointer; out wstCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_emst(ste: Pointer; locationCode:PAnsiChar; out emstCTD:double; out emstSupplementalCTD:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_pa_emst(ste: Pointer; locationCode:PAnsiChar; out taxRegWages_muni:double; out taxRegWages_school:double; out taxSupplemental_muni:double; out taxSupplemental_school:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_gross_up(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_gross_up(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_tax_count(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_tax_list(ste: Pointer; uniqueTaxID: PAnsiChar; out isResident: cint32; description: PAnsiChar; out rate: double; out wageBase: double; out taxLimitAmount: double; taxLimitPeriod:PAnsiChar; out isEmployerTax: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_tax_list_ext(ste: Pointer; uniqueTaxID: PAnsiChar; out isResident: cint32; description: PAnsiChar; out rate: double; out wageBase: double; out taxLimitAmount: double; taxLimitPeriod:PAnsiChar; taxInstallationDate:PAnsiChar; taxEffectiveDate:PAnsiChar; out credit: double; out creditLimit: double; out isEmployerTax: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_tax_list_full(ste: Pointer; uniqueTaxID: PAnsiChar; out isResident: cint32; description: PAnsiChar; out rate: double; out nonResRate: double; rateType: PAnsiChar; out wageBase: double; out taxLimitAmount: double; taxLimitPeriod: PAnsiChar; taxInstallationDate:PAnsiChar; taxEffectiveDate:PAnsiChar; out credit: double; out creditLimit: double; out isEmployerTax: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ca_tax_list(ste: Pointer; country: PAnsiChar; uniqueTaxID: PAnsiChar; out isResident: cint32; description: PAnsiChar; out LCPRate: double; out LCPAmount: double; out basicAmount: double; taxInstallationDate:PAnsiChar; taxEffectiveDate:PAnsiChar; out isEmployerTax: cint32; out v1Rate: double; out averageAssessmentRate: double; out maximumInsurable: double; out rate: double; out annual_max: double; out max_contribution: double; max_contribution_period: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_set_tax_list(ste: Pointer; locationCode: PAnsiChar; isResident: cint32; municipalityCode: PAnsiChar; schoolID: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_tax_list_full(ste: Pointer; locationCode: PAnsiChar; locationCodeFull: PAnsiChar; municipalityCode: PAnsiChar; schoolID: PAnsiChar; isResident: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_tax_id_list(ste: Pointer; searchString: PAnsiChar; uniqueTaxID: PAnsiChar; out isResident: cint32; description: PAnsiChar; out rate: double; out wageBase: double; out taxLimitAmount: double; taxLimitPeriod:PAnsiChar; out isEmployerTax: cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefit_status_list(ste: Pointer; searchString: PAnsiChar; uniqueTaxID: PAnsiChar; out isEmployerTax: cint32; out is401KPretax: cint32; out is403BPretax: cint32; out is457Pretax: cint32; out is125Pretax: cint32; out isFSAPretax: cint32; out isHSAPretax: cint32; out isSimpleIRAPretax: cint32; out is401KEmployerContribution: cint32; out is403BEmployerContribution: cint32; out is457EmployerContribution: cint32; out is125EmployerContribution: cint32; out isFSAEmployerContribution: cint32; out isHSAEmployerContribution: cint32; out isSimpleIRAEmployerContribution: cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefit_status_list_ext(ste: Pointer; searchString: PAnsiChar; uniqueTaxID: PAnsiChar; out isEmployerTax: cint32; out is401KPretax: cint32; out is403BPretax: cint32; out is457Pretax: cint32; out isRoth401KPretax: cint32; out isRoth403BPretax: cint32; out isRoth457Pretax: cint32; out is125Pretax: cint32; out isFSAPretax: cint32; out isFSADCPretax: cint32; out isHSAPretax: cint32; out isSimpleIRAPretax: cint32; out is401KEmployerContribution: cint32; out is403BEmployerContribution: cint32; out is457EmployerContribution: cint32; out isRoth401KEmployerContribution: cint32; out isRoth403BEmployerContribution: cint32; out isRoth457EmployerContribution: cint32; out is125EmployerContribution: cint32; out isFSAEmployerContribution: cint32; out isFSADCEmployerContribution: cint32; out isHSAEmployerContribution: cint32; out isSimpleIRAEmployerContribution: cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_benefit_status_list_json(ste: Pointer; searchString: PAnsiChar; out benefitStatusJsonString: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_nexus(ste: Pointer; locationCode: PAnsiChar; hasNexus:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_nexus(ste: Pointer; locationCode: PAnsiChar; out hasNexus:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_errors_list(ste: Pointer; out errNo: cint32; errMsg: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_get_taxcalc_count(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_taxcalc_list(ste: Pointer; locationCode: PAnsiChar; uniqueTaxID: PAnsiChar; description: PAnsiChar; out paytype: cuint16; out taxAmt:double; out grossWages:double; out subjectWages: double; out grossSubjectWages:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_get_fica_employer(ste: Pointer): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_medicare_employer(ste: Pointer): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ui(ste: Pointer; locationCode: PAnsiChar; rate: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ui_ext(ste: Pointer; locationCode: PAnsiChar; rate: double; overrideWageBase: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ui(ste: Pointer; locationCode: PAnsiChar; out rate:double; out grossWages:double; out subjectWages:double; out wageBase:double; out subjectWagesCTD:double; out excessWagesCTD:double; out subjectWagesQTD:double; out excessWagesQTD:double; out subjectWagesYTD:double; out excessWagesYTD:double; out taxAmt:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ui_surcharge(ste: Pointer; locationCode: PAnsiChar; surchargeTaxID: cint32; out rate: double; out grossWages: double; out subjectWages: double; out wageBase: double; out subjectWagesCTD: double; out excessWagesCTD: double; out subjectWagesQTD: double; out excessWagesQTD: double; out subjectWagesYTD: double; out excessWagesYTD: double; out taxAmt: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ui_surcharge(ste: Pointer; locationCode: PAnsiChar; surchargeTaxID: cint32; rate: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ruia(ste: Pointer; rate:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ruia(ste: Pointer; out rate:double; out grossWages:double; out subjectWages:double; out wageBase:double; out subjectWagesCTD:double; out excessWagesCTD:double; out taxAmt:double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_sdi_employer(ste: Pointer; locationCode: PAnsiChar; sdiTaxID: cint32; rate: double; sdiTaxYTD: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_sdi_employer_ext(ste: Pointer; locationCode: PAnsiChar; sdiTaxID: cint32; rate: double; overrideWageBase: double; sdiTaxYTD: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_sdi_employer(ste: Pointer; locationCode: PAnsiChar; sdiTaxID: cint32; out sdiTax: double ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_transit_tax(ste: Pointer; locationCode: PAnsiChar; transitTaxID: cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_transit_tax(ste: Pointer; locationCode: PAnsiChar; transitTaxID: cint32; out transitTax: double; out transitTaxSupplemental: double): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_wy_workers_comp(ste: Pointer; rate: double; isCorporateOfficer: cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_wy_workers_comp(ste: Pointer; out workersCompTax: double; out workersCompTaxSupplemental: double ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_wa_industrial(ste: Pointer; locationCode: PAnsiChar; rate: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_wa_industrial_ext(ste: Pointer; locationCode: PAnsiChar; sdiReference: PAnsiChar;  hours:double; rate:double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_wa_industrial(ste: Pointer; locationCode: PAnsiChar; out industrialInsurance: double; out industrialInsuranceSupplemental: double ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_wa_industrial_ext(ste: Pointer; locationCode:PAnsiChar; sdiReference:PAnsiChar; out industrialInsurance: double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_or_workers_comp(ste: Pointer; out workersCompTax: double; out workersCompTaxSupplemental: double): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ma_uhi(ste: Pointer; wagesTaxedYTD: double; overrideRate: double;  overrideWageBase: double; avgNumEmployees: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ma_uhi(ste: Pointer;  out rate: double; out grossWages: double; out subjectWages: double; out wageBase: double; out subjectWagesCTD: double; out excessWagesCTD: double; out subjectWagesQTD: double; out excessWagesQTD: double; out subjectWagesYTD: double; out excessWagesYTD: double; out taxAmt: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ma_emac(ste: Pointer; wagesTaxedYTD: double; overrideRate: double;  overrideWageBase: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ma_emac(ste: Pointer;  out rate: double; out grossWages: double; out subjectWages: double; out wageBase: double; out subjectWagesCTD: double; out excessWagesCTD: double; out subjectWagesQTD: double; out excessWagesQTD: double; out subjectWagesYTD: double; out excessWagesYTD: double; out taxAmt: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_emacs(ste : Pointer; locationCode: PAnsiChar; withheldYTD: double; overrideRate: double;  overrideWageBase: double; numEmployees: cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_emacs(ste : Pointer; locationCode: PAnsiChar; out rate: double; out grossWages: double; out subjectWages: double; out wageBase: double; out subjectWagesCTD: double; out excessWagesCTD: double; out subjectWagesQTD: double; out excessWagesQTD: double; out subjectWagesYTD: double; out excessWagesYTD: double; out taxAmt: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_ecet(ste : Pointer; locationCode: PAnsiChar; withheldYTD: double; overrideRate: double;  overrideWageBase: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_ecet(ste : Pointer; locationCode: PAnsiChar; out ecetTax: double; out ecetTaxSupplemental: double ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_mctmt(ste: Pointer; out mctmtTax: double; out mctmtTaxSupplemental: double ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_head_tax(ste: Pointer; locationCode: PAnsiChar; numberEmployees: cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_head_tax(ste: Pointer; locationCode: PAnsiChar ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_percent_payroll(ste: Pointer; locationCode: PAnsiChar; taxID: cint32; totalWages: double; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_percent_payroll_ext(ste: Pointer; locationCode: PAnsiChar; taxID: cint32; totalWages: double; isExempt:cint32; totalWagesYTD: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_percent_payroll(ste: Pointer; locationCode: PAnsiChar; taxID: cint32 ): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_calculate_employer(ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_set_washington_pfml(ste: Pointer; numberEmployees:cint32; employerElectedPercentage: double; employerElectedAmt: double; ytdWH: double; wagesYTD: double; autoAdjust:cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_washington_pfml_ext(ste: Pointer; numberEmployees:cint32; employerElectedPercentage: double; ytdWH_EE: double; ytdWH_ER: double; wagesYTD: double; autoAdjust:cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_washington_pfml(ste: Pointer; out FLPremium_EE: double; out MLPremium_EE: double; out FLPremium_ER: double; out MLPremium_ER: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_washington_pfml_ext(ste: Pointer; out FLPremium_EE: double; out MLPremium_EE: double; out FLPremium_ER: double; out MLPremium_ER: double; out er_contribution: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_set_massachusetts_pfml(ste: Pointer; numberW2workers:cint32; number1099workers:cint32; employerPercentageFamilyLeave: double; employerPercentageMedicalLeave: double; ytdWH: double; wagesYTD: double; autoAdjust:cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_massachusetts_pfml_ext(ste: Pointer; numberW2workers:cint32; number1099workers:cint32; employerPercentageFamilyLeave: double; employerPercentageMedicalLeave: double; ytdWH_EE: double; ytdWH_ER: double; wagesYTD: double; autoAdjust:cint32; isExempt:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_massachusetts_pfml(ste: Pointer; out FLPremium_EE: double; out MLPremium_EE: double; out FLPremium_ER: double; out MLPremium_ER: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_massachusetts_pfml_ext(ste: Pointer; out FLPremium_EE: double; out MLPremium_EE: double; out FLPremium_ER: double; out MLPremium_ER: double; out er_contribution_family: double; out er_contribution_medical: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_oregon_cspt(ste: Pointer; isExempt:cint32 ; hourlyRate: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_set_oregon_cspt_ext(ste: Pointer; isExempt:cint32 ; isEmployerLocationEugeneOnly:cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_oregon_cspt_employer(ste: Pointer; isExempt:cint32 ; numEmployees:cint32 ; companyWagesYTD: double ; grossQuarterlyWages: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_jurisdiction_data(ste: Pointer; uniqueTaxID: PAnsiChar; locationCode: PAnsiChar; isExempt:cint32; isResident:cint32; periodWH: double; mtdWH: double; qtdWH: double; ytdWH: double; additionalWH: double; roundResult:cint32; autoAdjust:cint32; hasNonResCertificate:cint32; overrideRate: double; overrideWageBase: double; forcedCalcRate: double; forcedCalcWageBase: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_set_jurisdiction_misc_parms(ste: Pointer; uniqueTaxID: PAnsiChar; key: PAnsiChar; value: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_jurisdiction_misc_parms_list(ste: Pointer; uniqueTaxID: PAnsiChar; stateAbbreviation: PAnsiChar; stateNo: PAnsiChar; parmName: PAnsiChar; description: PAnsiChar; regex: PAnsiChar; out regexType:cint32; regexDescription: PAnsiChar; certificateLineNo: PAnsiChar; listValues: PAnsiChar; defaultValue: PAnsiChar; helpText: PAnsiChar; out dataType:cint32; out isOptional:cint32 ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_jurisdiction_calculations(ste: Pointer; locationCode: PAnsiChar; uniqueTaxID: PAnsiChar; out isResident: cint32; out payType: cint32; out isUnemploymentTax: cint32; description: PAnsiChar; out tax: double; out grossWages: double; out subjectWages: double; out grossSubjectWages: double; out rate: double; out wageBase: double; out subjectWagesCTD: double; out excessWagesCTD: double; out subjectWagesQTD: double; out excessWagesQTD: double; out subjectWagesYTD: double; out excessWagesYTD: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_jurisdiction_calculation(ste: Pointer; uniqueTaxID: PAnsiChar; wageType:cint32; locationCode: PAnsiChar; taxID: PAnsiChar; out isResident: cint32; out payType: cint32; out isUnemploymentTax: cint32; description: PAnsiChar; out tax: double; out grossWages: double; out subjectWages: double; out grossSubjectWages: double; out rate: double; out wageBase: double; out subjectWagesCTD: double; out excessWagesCTD: double; out subjectWagesQTD: double; out excessWagesQTD: double; out subjectWagesYTD: double; out excessWagesYTD: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_jurisdiction_calculation_subaccts(ste: Pointer; uniqueTaxID: PAnsiChar; out wageType: cint32; description: PAnsiChar; out taxAmt: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_get_jurisdiction_calculation_metadata(ste: Pointer; uniqueTaxID: PAnsiChar; wType:cint32; out wageType: cint32; description: PAnsiChar; out amount: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_xml(ste: Pointer; xmlStringIN: PAnsiChar; validateXML: cint32; schemaVersion: PAnsiChar; responseType: PAnsiChar ): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_json(ste: Pointer; jsonStringIN: PAnsiChar; validateJSON: cint32; schemaVersion: PAnsiChar; responseType: PAnsiChar ): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_ca_calculate(ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_cpp(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_qpp(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_qpp_employer(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_ei(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_ei_employer(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_bonus_cpp(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_bonus_qpp(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_bonus_ei(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_federal_tax(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_provincial_tax(ste: Pointer; locationCode:PAnsiChar):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_quebec_single_payment_tax(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_calculated_bonus_tax(ste: Pointer; locationCode:PAnsiChar):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_calculated_lumpsum_tax(ste: Pointer; locationCode:PAnsiChar):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_federal_values(ste: Pointer;  totalClaimAmountFederal:double;  approvedSharesFederal:double; taxCreditFederal:double; ytdWH:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_ca_set_federal(ste: Pointer;  exemptStatus: cint32; totalClaimAmountFederal:double;  approvedSharesFederal:double; taxCreditFederal:double; ytdWH:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_provincial(ste: Pointer; exemptStatus: cint32; provinceNumber:PAnsiChar; totalClaimAmountProvincial:double; approvedSharesProvincial:double; taxCreditProvincial:double; TD1TaxCredit:double; prescribedZoneAmount:double; ytdWH:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_provincial_values(ste: Pointer; provinceNumber:PAnsiChar; totalClaimAmountProvincial:double; approvedSharesProvincial:double; taxCreditProvincial:double; TD1TaxCredit:double; prescribedZoneAmount:double; ytdWH:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_ca_set_reductions(ste: Pointer; approvedShares:double; annualIncomeReductions:double; payPeriodIncomeReductions:double; cppReductions:double; eiReductions:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_ca_set_federal_reductions(ste: Pointer; approvedShares:double; annualIncomeReductions:double; payPeriodIncomeReductions:double; cppReductions:double; eiReductions:double; HD:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_ca_set_provincial_reductions(ste: Pointer; locationCode:PAnsiChar; annualProvincialIncomeReductions:double; payPeriodProvincialIncomeReductions:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;

function ste_ca_set_deductions(ste: Pointer; approvedShares:double; annualIncomeDeductions:double; payPeriodIncomeDeductions:double; cppDeductions:double; eiDeductions:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_federal_deductions(ste: Pointer; approvedShares:double; annualIncomeDeductions:double; payPeriodIncomeDeductions:double; cppDeductions:double; eiDeductions:double; HD:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_provincial_deductions(ste: Pointer; locationCode:PAnsiChar; annualProvincialIncomeDeductions:double; payPeriodProvincialIncomeDeductions:double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_ca_set_exempts(ste: Pointer; eiExempt:cint32; cppExempt:cint32; taxExempt:cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF}; deprecated;
function ste_ca_set_bonus_tax(ste: Pointer; tax: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_calc_quebec_credit_amount(ste: Pointer ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_td1_get_provincial_tax_credit(ste: Pointer; locationCode: PAnsiChar):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_calc_total_claim_amount(ste: Pointer; locationCode: PAnsiChar ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_quebec_calc_get_federal(ste: Pointer; out federalTax:double; out ei:double):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_quebec_health_exemption(ste: Pointer; quebecHealthExempt: cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_td1_get_total_claim_amount(ste: Pointer):double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_cpp(ste: Pointer; exemptStatus: cint32; ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_qpp(ste: Pointer; exemptStatus: cint32; ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_ei(ste: Pointer; exemptStatus: cint32; ytd: double ): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_quebec_set_qpip(ste: Pointer; exemptStatus: cint32; emp_ytd: double; er_ytd: double): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_quebec_get_qpip(ste: Pointer; out qpip:double; out qpipEmp:double): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_set_provincial_workers_comp(ste: Pointer; locationCode: PAnsiChar; withheldYTD: double; wcRate: double; overrideWageBase: double; autoAdjust: cint32; isExempt:cint32): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_ca_get_provincial_workers_comp(ste: Pointer; locationCode: PAnsiChar): double;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

function ste_start_paycalc_session_recording(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_stop_paycalc_session_recording(ste: Pointer): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_paycalc_session(ste: Pointer; var errorCode: cuint16; var dataLength: csize_t): Pointer;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_replay_paycalc_session(ste: Pointer; session_data: Pointer; dataLength: csize_t): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_get_paycalc_session_as_string(ste: Pointer; var errorCode: cuint16): PAnsiChar;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};
function ste_replay_paycalc_session_string(ste: Pointer; session_data: PAnsiChar): cuint16;{$IFDEF USE_CDECL}cdecl{$ELSE}stdcall{$ENDIF}; external{$IFDEF DCC} stelib{$ENDIF};

implementation

end.
