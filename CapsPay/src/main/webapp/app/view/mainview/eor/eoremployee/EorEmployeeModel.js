/**
 * Main's eor - Eor Employee details viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.common.EmployeeType', 'CapsPay.model.eor.EorEmployeeData', 'CapsPay.model.eor.EorEmployeeClientRehire', 'CapsPay.model.eor.EorEmployeeDeduction', 'CapsPay.model.eor.EorEmployeeDeductionUnion', 'CapsPay.model.setup.DeductionType', 'CapsPay.model.client.ClientTKCombo',
			'CapsPay.model.eor.EorEmployeeDirectDeposit', 'CapsPay.model.eor.GarnishmentType', 'CapsPay.model.eor.EorEmployeeI9', 'CapsPay.model.eor.EorEmployeeGarnishment', 'CapsPay.model.eor.EorEmployeeMinorTrustFund', 'CapsPay.model.eor.MinorTrustFund',
			'CapsPay.model.eor.EorEmployeeCorporation', 'CapsPay.model.eor.EorEmployeeCorporationState', 'CapsPay.model.eor.EorEmployeeHeadTaxOptOut'],
	alias : 'viewmodel.eor-eoremployee-viewmodel',
	stores : {
		// for Employee Search Combo
		eorEmployeeSearchComboList : {
			fields : ['searchType', 'searchBy'],
			data : [{
				"searchType" : "SSN",
				"searchBy" : "SSN#"
			}, {
				"searchType" : "AlternateEmployeeID",
				"searchBy" : "ETC Employee ID"
			}, {
				"searchType" : "SSN4LastName",
				"searchBy" : "Last 4 of SSN# + Last Name"
			}, {
				"searchType" : "Names",
				"searchBy" : "Last Name, First Name"
			}, {
				"searchType" : "Phone",
				"searchBy" : "Phone"
			}, {
				"searchType" : "Corp",
				"searchBy" : "Corporation name"
			}, {
				"searchType" : "CorpFedId",
				"searchBy" : "Corporation Federal ID"
			}, {
				"searchType" : "ClientEmployeeID",
				"searchBy" : "Client Employee ID (Alt ID, Client ID)"
			}]
		},
		// Eor Employee Data Tab
		/* Employee Data store */
		eorEmployeeDataNoteList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// For Eor Employee Client Rehire Combo List
		eorEmployeeClientRehireComboList : {
			model : 'CapsPay.model.eor.EorEmployeeClientRehire',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeClientRehireList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// For Eor Employee Customer Num search
		eorEmployeeCustomerNum : {
			fields : [{
				name : 'clientId',
				type : 'int'
			}, {
				name : 'amCustomerNum',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeCustomerNum',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// For Employee Type Combo List
		employeeTypeComboList : {
			model : 'CapsPay.model.common.EmployeeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// For Corporation Type Combo List
		corporationTypeComboList : {
			fields : ['corpType', 'corporationTypeValue'],
			data : [{
				"corpType" : "C",
				"corporationTypeValue" : "C Corporation"
			}, {
				"corpType" : "S",
				"corporationTypeValue" : "S Corporation"
			}, {
				"corpType" : "L",
				"corporationTypeValue" : "LLC Taxed as corp"
			}, {
				"corpType" : "K",
				"corporationTypeValue" : "LLC Taxed as partnership"
			}, {
				"corpType" : "P",
				"corporationTypeValue" : "Partnership (LP or GP)"
			}]
		},
		// For Employee Pay Frequency Combo List
		payFrequencyList : {
			fields : ['payFrequencyId', 'payFrequencyValue'],
			data : [{
				"payFrequencyId" : "D",
				"payFrequencyValue" : "Daily"
			}, {
				"payFrequencyId" : "W",
				"payFrequencyValue" : "Weekly"
			}, {
				"payFrequencyId" : "BW",
				"payFrequencyValue" : "Biweekly"
			}, {
				"payFrequencyId" : "SM",
				"payFrequencyValue" : "Semi-Monthly"
			}, {
				"payFrequencyId" : "M",
				"payFrequencyValue" : "Monthly"
			}, {
				"payFrequencyId" : "Q",
				"payFrequencyValue" : "Quarterly"
			}, {
				"payFrequencyId" : "SA",
				"payFrequencyValue" : "Semi-Annual"
			}, {
				"payFrequencyId" : "A",
				"payFrequencyValue" : "Annual"
			}
			]
		},
		// For Employee Gender Combo List
		employeeGenderList : {
			fields : ['genderId', 'genderName'],
			data : [{
				"genderId" : "M",
				"genderName" : "Male"
			}, {
				"genderId" : "F",
				"genderName" : "Female"
			}, {
				"genderId" : "N",
				"genderName" : "None Given"
			}]
		},
		// For Employee Citizen Status Combo List
		employeeCitizenStatusList : {
			fields : ['citizenId', 'citizenDes'],
			data : [{
				"citizenId" : "C",
				"citizenDes" : "Citizen"
			}, {
				"citizenId" : "G",
				"citizenDes" : "Green Card"
			}, {
				"citizenId" : "A",
				"citizenDes" : "Non-res alien"
			}, {
				"citizenId" : "N",
				"citizenDes" : "Non-citizen"
			}, {
				"citizenId" : "",
				"citizenDes" : " "
			}]
		},
		// For Employee Ethnicity Combo List
		employeeEthnicityList : {
			fields : ['idEthnicity', 'valueEthnicity'],
			data : [{
				"idEthnicity" : "W",
				"valueEthnicity" : "White/Caucasian"
			}, {
				"idEthnicity" : "I",
				"valueEthnicity" : "American Indian or Alaska Native"
			}, {
				"idEthnicity" : "A",
				"valueEthnicity" : "Asian"
			}, {
				"idEthnicity" : "B",
				"valueEthnicity" : "Black or African American"
			}, {
				"idEthnicity" : "H",
				"valueEthnicity" : "Hispanic/Latino"
			}, {
				"idEthnicity" : "P",
				"valueEthnicity" : "Native Hawaiian or Other Pacific Islander"
			}, {
				"idEthnicity" : "M",
				"valueEthnicity" : "Two or  More Races"
			}, {
				"idEthnicity" : "C",
				"valueEthnicity" : "Choose not to disclose"
			}]
		},
		// For Employee Status Combo List
		employeeStatusList : {
			fields : ['statusId', 'statusDescription'],
			data : [{
				"statusId" : "A",
				"statusDescription" : "Active"
			}, {
				"statusId" : "N",
				"statusDescription" : "Do not use"
			}, {
				"statusId" : "I",
				"statusDescription" : "Inactive"
			}, {
				"statusId" : "T",
				"statusDescription" : "Terminated"
			}, {
				"statusId" : "D",
				"statusDescription" : "Draft"
			}, {
				"statusId" : "P",
				"statusDescription" : "Pending"
			}, {
				"statusId" : "E",
				"statusDescription" : "Deceased"
			}, {
				"statusId" : "X",
				"statusDescription" : "SSN Invalid"
			}, {
				"statusId" : "M",
				"statusDescription" : "SSN Mismatch"
			}]
		},
		// For Filing Status Combo List
		filingStatusList : {
			fields : ['filingStatus', 'filingStatusDesc'],
			data : [{
				"filingStatus" : "1",
				"filingStatusDesc" : "Single"
			}, {
				"filingStatus" : "2",
				"filingStatusDesc" : "Married"
			}, {
				"filingStatus" : "3",
				"filingStatusDesc" : "Married Use Single Rate"
			}, {
				"filingStatus" : "4",
				"filingStatusDesc" : "Non-resident Alien"
			}]
		},
		// For Filing Status Combo List for current W4
		currentFilingStatusList : {
			fields : ['filingStatus', 'filingStatusDesc'],
			data : [{
				"filingStatus" : "5",
				"filingStatusDesc" : "Single or Married filing separately"
			}, {
				"filingStatus" : "6",
				"filingStatusDesc" : "Married filing jointly or Qualifying widow(er)"
			}, {
				"filingStatus" : "7",
				"filingStatusDesc" : "Head of household"
			}, {
				"filingStatus" : "4",
				"filingStatusDesc" : "Nonresident Alien"
			}]
		},

		// For Country combo list
		countryList : {
			model : 'CapsPay.model.common.Country',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getCountryList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		countryMailingList : {
			model : 'CapsPay.model.common.Country',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getCountryList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for State combo list
		stateComboList : {
			fields : ['state', 'iso', 'name'],
			data : [{
				"state" : "AL",
				"iso" : "US",
				"name" : "ALABAMA"
			}, {
				"state" : "AK",
				"iso" : "US",
				"name" : "ALASKA"
			}, {
				"state" : "AS",
				"iso" : "US",
				"name" : "AMERICAN SAMOA"
			}, {
				"state" : "AZ",
				"iso" : "US",
				"name" : "ARIZONA"
			}, {
				"state" : "AR",
				"iso" : "US",
				"name" : "ARKANSAS"
			}, {
				"state" : "CA",
				"iso" : "US",
				"name" : "CALIFORNIA"
			}, {
				"state" : "CO",
				"iso" : "US",
				"name" : "COLORADO"
			}, {
				"state" : "CT",
				"iso" : "US",
				"name" : "CONNECTICUT"
			}, {
				"state" : "DE",
				"iso" : "US",
				"name" : "DELAWARE"
			}, {
				"state" : "DC",
				"iso" : "US",
				"name" : "DISTRICT OF COLUMBIA"
			}, {
				"state" : "FM",
				"iso" : "US",
				"name" : "FEDERATED STATES OF MICRONESIA"
			}, {
				"state" : "FL",
				"iso" : "US",
				"name" : "FLORIDA"
			}, {
				"state" : "GA",
				"iso" : "US",
				"name" : "GEORGIA"
			}, {
				"state" : "GU",
				"iso" : "US",
				"name" : "GUAM"
			}, {
				"state" : "HI",
				"iso" : "US",
				"name" : "HAWAII"
			}, {
				"state" : "ID",
				"iso" : "US",
				"name" : "IDAHO"
			}, {
				"state" : "IL",
				"iso" : "US",
				"name" : "ILLINOIS"
			}, {
				"state" : "IN",
				"iso" : "US",
				"name" : "INDIANA"
			}, {
				"state" : "IA",
				"iso" : "US",
				"name" : "IOWA"
			}, {
				"state" : "KS",
				"iso" : "US",
				"name" : "KANSAS"
			}, {
				"state" : "KY",
				"iso" : "US",
				"name" : "KENTUCKY"
			}, {
				"state" : "LA",
				"iso" : "US",
				"name" : "LOUISIANA"
			}, {
				"state" : "ME",
				"iso" : "US",
				"name" : "MAINE"
			}, {
				"state" : "MH",
				"iso" : "US",
				"name" : "MARSHALL ISLANDS"
			}, {
				"state" : "MD",
				"iso" : "US",
				"name" : "MARYLAND"
			}, {
				"state" : "MA",
				"iso" : "US",
				"name" : "MASSACHUSETTS"
			}, {
				"state" : "MI",
				"iso" : "US",
				"name" : "MICHIGAN"
			}, {
				"state" : "MN",
				"iso" : "US",
				"name" : "MINNESOTA"
			}, {
				"state" : "MS",
				"iso" : "US",
				"name" : "MISSISSIPPI"
			}, {
				"state" : "MO",
				"iso" : "US",
				"name" : "MISSOURI"
			}, {
				"state" : "MT",
				"iso" : "US",
				"name" : "MONTANA"
			}, {
				"state" : "NE",
				"iso" : "US",
				"name" : "NEBRASKA"
			}, {
				"state" : "NV",
				"iso" : "US",
				"name" : "NEVADA"
			}, {
				"state" : "NH",
				"iso" : "US",
				"name" : "NEW HAMPSHIRE"
			}, {
				"state" : "NJ",
				"iso" : "US",
				"name" : "NEW JERSEY"
			}, {
				"state" : "NM",
				"iso" : "US",
				"name" : "NEW MEXICO"
			}, {
				"state" : "NY",
				"iso" : "US",
				"name" : "NEW YORK"
			}, {
				"state" : "NC",
				"iso" : "US",
				"name" : "NORTH CAROLINA"
			}, {
				"state" : "ND",
				"iso" : "US",
				"name" : "NORTH DAKOTA"
			}, {
				"state" : "MP",
				"iso" : "US",
				"name" : "NORTHERN MARIANA ISLANDS"
			}, {
				"state" : "OH",
				"iso" : "US",
				"name" : "OHIO"
			}, {
				"state" : "OK",
				"iso" : "US",
				"name" : "OKLAHOMA"
			}, {
				"state" : "OR",
				"iso" : "US",
				"name" : "OREGON"
			}, {
				"state" : "PW",
				"iso" : "US",
				"name" : "PALAU"
			}, {
				"state" : "PA",
				"iso" : "US",
				"name" : "PENNSYLVANIA"
			}, {
				"state" : "PR",
				"iso" : "US",
				"name" : "PUERTO RICO"
			}, {
				"state" : "RI",
				"iso" : "US",
				"name" : "RHODE ISLAND"
			}, {
				"state" : "SC",
				"iso" : "US",
				"name" : "SOUTH CAROLINA"
			}, {
				"state" : "SD",
				"iso" : "US",
				"name" : "SOUTH DAKOTA"
			}, {
				"state" : "TN",
				"iso" : "US",
				"name" : "TENNESSEE"
			}, {
				"state" : "TX",
				"iso" : "US",
				"name" : "TEXAS"
			}, {
				"state" : "UT",
				"iso" : "US",
				"name" : "UTAH"
			}, {
				"state" : "VT",
				"iso" : "US",
				"name" : "VERMONT"
			}, {
				"state" : "VI",
				"iso" : "US",
				"name" : "VIRGIN ISLANDS"
			}, {
				"state" : "VA",
				"iso" : "US",
				"name" : "VIRGINIA"
			}, {
				"state" : "WA",
				"iso" : "US",
				"name" : "WASHINGTON"
			}, {
				"state" : "WV",
				"iso" : "US",
				"name" : "WEST VIRGINIA"
			}, {
				"state" : "WI",
				"iso" : "US",
				"name" : "WISCONSIN"
			}, {
				"state" : "WY",
				"iso" : "US",
				"name" : "WYOMING"
			},
			// CANADIAN
			{
				"state" : "AB",
				"iso" : "CA",
				"name" : "ALBERTA"
			}, {
				"state" : "BC",
				"iso" : "CA",
				"name" : "BRITISH"
			}, {
				"state" : "MB",
				"iso" : "CA",
				"name" : "MANITOBA"
			}, {
				"state" : "NB",
				"iso" : "CA",
				"name" : "NEW BRUNSWICK"
			}, {
				"state" : "NL",
				"iso" : "CA",
				"name" : "NEWFOUNDLAND AND LABRADOR"
			}, {
				"state" : "NT",
				"iso" : "CA",
				"name" : "NORTHWEST TERRITORIES"
			}, {
				"state" : "NS",
				"iso" : "CA",
				"name" : "NOVA SCOTIA"
			}, {
				"state" : "NU",
				"iso" : "CA",
				"name" : "NUNAVUT"
			}, {
				"state" : "PE",
				"iso" : "CA",
				"name" : "PRINCE EDWARD ISLAND"
			}, {
				"state" : "SK",
				"iso" : "CA",
				"name" : "SASKATCHEWAN"
			}, {
				"state" : "ON",
				"iso" : "CA",
				"name" : "ONTARIO"
			}, {
				"state" : "QC",
				"iso" : "CA",
				"name" : "QUEBEC"
			}, {
				"state" : "YT",
				"iso" : "CA",
				"name" : "YUKON"
			}]
		},

		stateComboMailingList : {
			fields : ['state', 'iso', 'name'],
			data : [{
				"state" : "AL",
				"iso" : "US",
				"name" : "ALABAMA"
			}, {
				"state" : "AK",
				"iso" : "US",
				"name" : "ALASKA"
			}, {
				"state" : "AS",
				"iso" : "US",
				"name" : "AMERICAN SAMOA"
			}, {
				"state" : "AZ",
				"iso" : "US",
				"name" : "ARIZONA"
			}, {
				"state" : "AR",
				"iso" : "US",
				"name" : "ARKANSAS"
			}, {
				"state" : "CA",
				"iso" : "US",
				"name" : "CALIFORNIA"
			}, {
				"state" : "CO",
				"iso" : "US",
				"name" : "COLORADO"
			}, {
				"state" : "CT",
				"iso" : "US",
				"name" : "CONNECTICUT"
			}, {
				"state" : "DE",
				"iso" : "US",
				"name" : "DELAWARE"
			}, {
				"state" : "DC",
				"iso" : "US",
				"name" : "DISTRICT OF COLUMBIA"
			}, {
				"state" : "FM",
				"iso" : "US",
				"name" : "FEDERATED STATES OF MICRONESIA"
			}, {
				"state" : "FL",
				"iso" : "US",
				"name" : "FLORIDA"
			}, {
				"state" : "GA",
				"iso" : "US",
				"name" : "GEORGIA"
			}, {
				"state" : "GU",
				"iso" : "US",
				"name" : "GUAM"
			}, {
				"state" : "HI",
				"iso" : "US",
				"name" : "HAWAII"
			}, {
				"state" : "ID",
				"iso" : "US",
				"name" : "IDAHO"
			}, {
				"state" : "IL",
				"iso" : "US",
				"name" : "ILLINOIS"
			}, {
				"state" : "IN",
				"iso" : "US",
				"name" : "INDIANA"
			}, {
				"state" : "IA",
				"iso" : "US",
				"name" : "IOWA"
			}, {
				"state" : "KS",
				"iso" : "US",
				"name" : "KANSAS"
			}, {
				"state" : "KY",
				"iso" : "US",
				"name" : "KENTUCKY"
			}, {
				"state" : "LA",
				"iso" : "US",
				"name" : "LOUISIANA"
			}, {
				"state" : "ME",
				"iso" : "US",
				"name" : "MAINE"
			}, {
				"state" : "MH",
				"iso" : "US",
				"name" : "MARSHALL ISLANDS"
			}, {
				"state" : "MD",
				"iso" : "US",
				"name" : "MARYLAND"
			}, {
				"state" : "MA",
				"iso" : "US",
				"name" : "MASSACHUSETTS"
			}, {
				"state" : "MI",
				"iso" : "US",
				"name" : "MICHIGAN"
			}, {
				"state" : "MN",
				"iso" : "US",
				"name" : "MINNESOTA"
			}, {
				"state" : "MS",
				"iso" : "US",
				"name" : "MISSISSIPPI"
			}, {
				"state" : "MO",
				"iso" : "US",
				"name" : "MISSOURI"
			}, {
				"state" : "MT",
				"iso" : "US",
				"name" : "MONTANA"
			}, {
				"state" : "NE",
				"iso" : "US",
				"name" : "NEBRASKA"
			}, {
				"state" : "NV",
				"iso" : "US",
				"name" : "NEVADA"
			}, {
				"state" : "NH",
				"iso" : "US",
				"name" : "NEW HAMPSHIRE"
			}, {
				"state" : "NJ",
				"iso" : "US",
				"name" : "NEW JERSEY"
			}, {
				"state" : "NM",
				"iso" : "US",
				"name" : "NEW MEXICO"
			}, {
				"state" : "NY",
				"iso" : "US",
				"name" : "NEW YORK"
			}, {
				"state" : "NC",
				"iso" : "US",
				"name" : "NORTH CAROLINA"
			}, {
				"state" : "ND",
				"iso" : "US",
				"name" : "NORTH DAKOTA"
			}, {
				"state" : "MP",
				"iso" : "US",
				"name" : "NORTHERN MARIANA ISLANDS"
			}, {
				"state" : "OH",
				"iso" : "US",
				"name" : "OHIO"
			}, {
				"state" : "OK",
				"iso" : "US",
				"name" : "OKLAHOMA"
			}, {
				"state" : "OR",
				"iso" : "US",
				"name" : "OREGON"
			}, {
				"state" : "PW",
				"iso" : "US",
				"name" : "PALAU"
			}, {
				"state" : "PA",
				"iso" : "US",
				"name" : "PENNSYLVANIA"
			}, {
				"state" : "PR",
				"iso" : "US",
				"name" : "PUERTO RICO"
			}, {
				"state" : "RI",
				"iso" : "US",
				"name" : "RHODE ISLAND"
			}, {
				"state" : "SC",
				"iso" : "US",
				"name" : "SOUTH CAROLINA"
			}, {
				"state" : "SD",
				"iso" : "US",
				"name" : "SOUTH DAKOTA"
			}, {
				"state" : "TN",
				"iso" : "US",
				"name" : "TENNESSEE"
			}, {
				"state" : "TX",
				"iso" : "US",
				"name" : "TEXAS"
			}, {
				"state" : "UT",
				"iso" : "US",
				"name" : "UTAH"
			}, {
				"state" : "VT",
				"iso" : "US",
				"name" : "VERMONT"
			}, {
				"state" : "VI",
				"iso" : "US",
				"name" : "VIRGIN ISLANDS"
			}, {
				"state" : "VA",
				"iso" : "US",
				"name" : "VIRGINIA"
			}, {
				"state" : "WA",
				"iso" : "US",
				"name" : "WASHINGTON"
			}, {
				"state" : "WV",
				"iso" : "US",
				"name" : "WEST VIRGINIA"
			}, {
				"state" : "WI",
				"iso" : "US",
				"name" : "WISCONSIN"
			}, {
				"state" : "WY",
				"iso" : "US",
				"name" : "WYOMING"
			},
			// CANADIAN
			{
				"state" : "AB",
				"iso" : "CA",
				"name" : "ALBERTA"
			}, {
				"state" : "BC",
				"iso" : "CA",
				"name" : "BRITISH"
			}, {
				"state" : "MB",
				"iso" : "CA",
				"name" : "MANITOBA"
			}, {
				"state" : "NB",
				"iso" : "CA",
				"name" : "NEW BRUNSWICK"
			}, {
				"state" : "NL",
				"iso" : "CA",
				"name" : "NEWFOUNDLAND AND LABRADOR"
			}, {
				"state" : "NT",
				"iso" : "CA",
				"name" : "NORTHWEST TERRITORIES"
			}, {
				"state" : "NS",
				"iso" : "CA",
				"name" : "NOVA SCOTIA"
			}, {
				"state" : "NU",
				"iso" : "CA",
				"name" : "NUNAVUT"
			}, {
				"state" : "PE",
				"iso" : "CA",
				"name" : "PRINCE EDWARD ISLAND"
			}, {
				"state" : "SK",
				"iso" : "CA",
				"name" : "SASKATCHEWAN"
			}, {
				"state" : "ON",
				"iso" : "CA",
				"name" : "ONTARIO"
			}, {
				"state" : "QC",
				"iso" : "CA",
				"name" : "QUEBEC"
			}, {
				"state" : "YT",
				"iso" : "CA",
				"name" : "YUKON"
			}]
		},
		// Eor Employee Data Tab ends

		// Client Tab Starts
		/* clients store declaration */
		eorEmployeeClientListTab : {
			fields : [/* {name:'ssn',type : 'string'}, */{
				name : 'clientName',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeClientByEorEmployeeId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Client Tab Ends

		// Eor Deduction Tab Starts
		// Deduction Store Declaration
		eorEmployeeDeductionListTab : {
			model : 'CapsPay.model.eor.EorEmployeeDeduction',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeDeductionByEorEmployeeId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		deductionTypeComboList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'batchDeductionController/getDeductionTypeComboList',
				extraParams : {
					isUnionDeduction : 0
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		clientTKComboList : {
			model : 'CapsPay.model.client.ClientTKCombo',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientController/clientClientTkComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		unionList : {
			model : 'CapsPay.model.eor.EorEmployeeDeductionUnion',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionComboListForDeductions',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		eorEmployeeDeductionNoteList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// For Inactive Reason Combo List
		deductionInactiveReasonList : {
			fields : ['inactive', 'inactiveDescription'],
			data : [{
				"inactive" : "AWAITING",
				"inactiveDescription" : "Awaiting Approval"
			}, {
				"inactive" : "TEMPORARY",
				"inactiveDescription" : "Temporarily Disabled"
			}, {
				"inactive" : "CANCELLED",
				"inactiveDescription" : "Cancelled"
			}, {
				"inactive" : "FULLYRECOUPED",
				"inactiveDescription" : "Fully Recouped"
			}]
		},
		// for When to deduct Combo list
		deductionWhentoDeductList : {
			fields : ['whentoDeduct', 'whentoDeductDesc'],
			data : [{
				"whentoDeduct" : "PC",
				"whentoDeductDesc" : "Per Pay Check"
			}, {
				"whentoDeduct" : "AP",
				"whentoDeductDesc" : "Per Work Period"
			}]
		},
		// for Calculate On Combo list
		deductionCalcOnList : {
			fields : ['calcOnValue', 'calcOnDescription'],
			data : [{
				"calcOnValue" : "G",
				"calcOnDescription" : "Gross"
			}, {
				"calcOnValue" : "TG",
				"calcOnDescription" : "Taxable Gross"
			}, {
				"calcOnValue" : "PG",
				"calcOnDescription" : "Pensionable Gross"
			}, {
				"calcOnValue" : "SG",
				"calcOnDescription" : "Scale Gross"
			}, {
				"calcOnValue" : "STG",
				"calcOnDescription" : "Straight Time Gross"
			}, {
				"calcOnValue" : "STH",
				"calcOnDescription" : "Straight Time Hours"
			}, {
				"calcOnValue" : "H",
				"calcOnDescription" : "Hours"
			}, {
				"calcOnValue" : "D",
				"calcOnDescription" : "Day"
			}, {
				"calcOnValue" : "F",
				"calcOnDescription" : "Flat"
			}]
		},

		// for Calc By Combo list
		deductionCalcByList : {
			fields : ['calcByValue', 'calcByDescription'],
			data : [{
				"calcByValue" : "P",
				"calcByDescription" : "Percentage"
			}, {
				"calcByValue" : "F",
				"calcByDescription" : "Flat"
			}]
		},
		// Eor Deduction Tab ends

		// Direct Deposit Starts
		eorEmployeeDirectDepositListTab : {
			model : 'CapsPay.model.eor.EorEmployeeDirectDeposit',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeDirectDepositListByEorEmployeeId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		eorEmployeeDirectDepositNoteList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Direct Deposit ends

		// For Employee Corp State Status Combo List
		employeeCorpStatusList : {
			fields : ['statusId', 'corpStatus'],
			data : [{
				"statusId" : "1",
				"corpStatus" : "Active"
			}, {
				"statusId" : "2",
				"corpStatus" : "Do not use"
			}, {
				"statusId" : "0",
				"corpStatus" : "Inactive"
			}]
		},
		// For Employee Corp State Status Combo List
		employeeCorpStateStatusList : {
			fields : ['statusId', 'corpStateStatus'],
			data : [{
				"statusId" : "ACT",
				"corpStateStatus" : "Active"
			}, {
				"statusId" : "SUS",
				"corpStateStatus" : "Suspended"
			}, {
				"statusId" : "DIS",
				"corpStateStatus" : "Dissolved"
			}, {
				"statusId" : "ETC",
				"corpStateStatus" : "Inactive"
			}]
		},
		eorEmployeeCorpStateList : {
			model : 'CapsPay.model.eor.EorEmployeeCorporationState',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeCorporationStateListById',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		countryCorpList : {
			model : 'CapsPay.model.common.Country',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getCountryList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		stateComboCorpList : {
			fields : ['state', 'iso', 'name'],
			data : [{
				"state" : "AL",
				"iso" : "US",
				"name" : "ALABAMA"
			}, {
				"state" : "AK",
				"iso" : "US",
				"name" : "ALASKA"
			}, {
				"state" : "AS",
				"iso" : "US",
				"name" : "AMERICAN SAMOA"
			}, {
				"state" : "AZ",
				"iso" : "US",
				"name" : "ARIZONA"
			}, {
				"state" : "AR",
				"iso" : "US",
				"name" : "ARKANSAS"
			}, {
				"state" : "CA",
				"iso" : "US",
				"name" : "CALIFORNIA"
			}, {
				"state" : "CO",
				"iso" : "US",
				"name" : "COLORADO"
			}, {
				"state" : "CT",
				"iso" : "US",
				"name" : "CONNECTICUT"
			}, {
				"state" : "DE",
				"iso" : "US",
				"name" : "DELAWARE"
			}, {
				"state" : "DC",
				"iso" : "US",
				"name" : "DISTRICT OF COLUMBIA"
			}, {
				"state" : "FM",
				"iso" : "US",
				"name" : "FEDERATED STATES OF MICRONESIA"
			}, {
				"state" : "FL",
				"iso" : "US",
				"name" : "FLORIDA"
			}, {
				"state" : "GA",
				"iso" : "US",
				"name" : "GEORGIA"
			}, {
				"state" : "GU",
				"iso" : "US",
				"name" : "GUAM"
			}, {
				"state" : "HI",
				"iso" : "US",
				"name" : "HAWAII"
			}, {
				"state" : "ID",
				"iso" : "US",
				"name" : "IDAHO"
			}, {
				"state" : "IL",
				"iso" : "US",
				"name" : "ILLINOIS"
			}, {
				"state" : "IN",
				"iso" : "US",
				"name" : "INDIANA"
			}, {
				"state" : "IA",
				"iso" : "US",
				"name" : "IOWA"
			}, {
				"state" : "KS",
				"iso" : "US",
				"name" : "KANSAS"
			}, {
				"state" : "KY",
				"iso" : "US",
				"name" : "KENTUCKY"
			}, {
				"state" : "LA",
				"iso" : "US",
				"name" : "LOUISIANA"
			}, {
				"state" : "ME",
				"iso" : "US",
				"name" : "MAINE"
			}, {
				"state" : "MH",
				"iso" : "US",
				"name" : "MARSHALL ISLANDS"
			}, {
				"state" : "MD",
				"iso" : "US",
				"name" : "MARYLAND"
			}, {
				"state" : "MA",
				"iso" : "US",
				"name" : "MASSACHUSETTS"
			}, {
				"state" : "MI",
				"iso" : "US",
				"name" : "MICHIGAN"
			}, {
				"state" : "MN",
				"iso" : "US",
				"name" : "MINNESOTA"
			}, {
				"state" : "MS",
				"iso" : "US",
				"name" : "MISSISSIPPI"
			}, {
				"state" : "MO",
				"iso" : "US",
				"name" : "MISSOURI"
			}, {
				"state" : "MT",
				"iso" : "US",
				"name" : "MONTANA"
			}, {
				"state" : "NE",
				"iso" : "US",
				"name" : "NEBRASKA"
			}, {
				"state" : "NV",
				"iso" : "US",
				"name" : "NEVADA"
			}, {
				"state" : "NH",
				"iso" : "US",
				"name" : "NEW HAMPSHIRE"
			}, {
				"state" : "NJ",
				"iso" : "US",
				"name" : "NEW JERSEY"
			}, {
				"state" : "NM",
				"iso" : "US",
				"name" : "NEW MEXICO"
			}, {
				"state" : "NY",
				"iso" : "US",
				"name" : "NEW YORK"
			}, {
				"state" : "NC",
				"iso" : "US",
				"name" : "NORTH CAROLINA"
			}, {
				"state" : "ND",
				"iso" : "US",
				"name" : "NORTH DAKOTA"
			}, {
				"state" : "MP",
				"iso" : "US",
				"name" : "NORTHERN MARIANA ISLANDS"
			}, {
				"state" : "OH",
				"iso" : "US",
				"name" : "OHIO"
			}, {
				"state" : "OK",
				"iso" : "US",
				"name" : "OKLAHOMA"
			}, {
				"state" : "OR",
				"iso" : "US",
				"name" : "OREGON"
			}, {
				"state" : "PW",
				"iso" : "US",
				"name" : "PALAU"
			}, {
				"state" : "PA",
				"iso" : "US",
				"name" : "PENNSYLVANIA"
			}, {
				"state" : "PR",
				"iso" : "US",
				"name" : "PUERTO RICO"
			}, {
				"state" : "RI",
				"iso" : "US",
				"name" : "RHODE ISLAND"
			}, {
				"state" : "SC",
				"iso" : "US",
				"name" : "SOUTH CAROLINA"
			}, {
				"state" : "SD",
				"iso" : "US",
				"name" : "SOUTH DAKOTA"
			}, {
				"state" : "TN",
				"iso" : "US",
				"name" : "TENNESSEE"
			}, {
				"state" : "TX",
				"iso" : "US",
				"name" : "TEXAS"
			}, {
				"state" : "UT",
				"iso" : "US",
				"name" : "UTAH"
			}, {
				"state" : "VT",
				"iso" : "US",
				"name" : "VERMONT"
			}, {
				"state" : "VI",
				"iso" : "US",
				"name" : "VIRGIN ISLANDS"
			}, {
				"state" : "VA",
				"iso" : "US",
				"name" : "VIRGINIA"
			}, {
				"state" : "WA",
				"iso" : "US",
				"name" : "WASHINGTON"
			}, {
				"state" : "WV",
				"iso" : "US",
				"name" : "WEST VIRGINIA"
			}, {
				"state" : "WI",
				"iso" : "US",
				"name" : "WISCONSIN"
			}, {
				"state" : "WY",
				"iso" : "US",
				"name" : "WYOMING"
			},
			// CANADIAN
			{
				"state" : "AB",
				"iso" : "CA",
				"name" : "ALBERTA"
			}, {
				"state" : "BC",
				"iso" : "CA",
				"name" : "BRITISH"
			}, {
				"state" : "MB",
				"iso" : "CA",
				"name" : "MANITOBA"
			}, {
				"state" : "NB",
				"iso" : "CA",
				"name" : "NEW BRUNSWICK"
			}, {
				"state" : "NL",
				"iso" : "CA",
				"name" : "NEWFOUNDLAND AND LABRADOR"
			}, {
				"state" : "NT",
				"iso" : "CA",
				"name" : "NORTHWEST TERRITORIES"
			}, {
				"state" : "NS",
				"iso" : "CA",
				"name" : "NOVA SCOTIA"
			}, {
				"state" : "NU",
				"iso" : "CA",
				"name" : "NUNAVUT"
			}, {
				"state" : "PE",
				"iso" : "CA",
				"name" : "PRINCE EDWARD ISLAND"
			}, {
				"state" : "SK",
				"iso" : "CA",
				"name" : "SASKATCHEWAN"
			}, {
				"state" : "ON",
				"iso" : "CA",
				"name" : "ONTARIO"
			}, {
				"state" : "QC",
				"iso" : "CA",
				"name" : "QUEBEC"
			}, {
				"state" : "YT",
				"iso" : "CA",
				"name" : "YUKON"
			}]
		},
		/* Garnishments tab Starts */
		eorEmployeeGarnishmentListTab : {
			model : 'CapsPay.model.eor.EorEmployeeGarnishment',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeGarnishmentListByEorEmployeeId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		garnishmentTypeComboList : {
			model : 'CapsPay.model.eor.GarnishmentType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getGarnishmentTypeCombo',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		creditGarnishmentTypeComboList : {
			model : 'CapsPay.model.eor.GarnishmentType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getGarnishmentTypeCombo',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		eorEmployeeGarnishmentNoteList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// For Garnishment Type Combo List
		garnishmentTypeList : {
			fields : ['garnishType', 'garnishTypeDesc'],
			data : [{
				"garnishType" : "IRS_LEVY",
				"garnishTypeDesc" : "IRS Levy"
			},{
				"garnishType" : "SUPPORT",
				"garnishTypeDesc" : "Support"
			}, {
				"garnishType" : "CHILD_SUPPORT",
				"garnishTypeDesc" : "Child Support"
			}, {
				"garnishType" : "BANKRUPTCY",
				"garnishTypeDesc" : "Bankruptcy"
			}, {
				"garnishType" : "STATE",
				"garnishTypeDesc" : "State"
			}, {
				"garnishType" : "OTHER",
				"garnishTypeDesc" : "Other"
			}, {
				"garnishType" : "CREDIT",
				"garnishTypeDesc" : "Credit"
			}, {
				"garnishType" : "OTHER_IRS",
				"garnishTypeDesc" : "OTHER_IRS"
			}, {
				"garnishType" : "OTHER_STATE",
				"garnishTypeDesc" : "OTHER_STATE"
			}, {
				"garnishType" : "SPOUSAL_SUPPORT",
				"garnishTypeDesc" : "Spousal Support"
			}]
		},
		// For Garnishment Inactive Reason Combo List
		garnishmentInactiveReasonList : {
			fields : ['inactive', 'inactiveDescription'],
			data : [{
				"inactive" : "TEMPORARY",
				"inactiveDescription" : "Temporarily Suspended"
			}, {
				"inactive" : "COMPLETED",
				"inactiveDescription" : "Completed"
			}, {
				"inactive" : "CANCELLED",
				"inactiveDescription" : "Cancelled"
			}, {
				"inactive" : "BANKRUPTCY",
				"inactiveDescription" : "Bankruptcy Order received"
			}, {
				"inactive" : "CANCELLED DUE TO COVID",
				"inactiveDescription" : "Due to COVID all student loans are cancelled"
			}, {
				"inactive" : "NO ACTIVITY",
				"inactiveDescription" : "No activity in last 5 years"
			}]
		},
		// For Garnishment Pay Cycle Combo List
			garnishmentPayCycleList : {
			fields : ['payFrequencyId', 'payFrequencyValue'],
			data : [ {"payFrequencyId" : "W",
				"payFrequencyValue" : "Weekly"
			}, {
				"payFrequencyId" : "BW",
				"payFrequencyValue" : "Biweekly"
			}, {
				"payFrequencyId" : "SM",
				"payFrequencyValue" : "Semi-Monthly"
			}, {
				"payFrequencyId" : "M",
				"payFrequencyValue" : "Monthly"
			}, {
				"payFrequencyId" : "A",
				"payFrequencyValue" : "Annual"
			}]
		},
		
		// for Account type Combo list
		accountTypeList : {
			fields : ['accType', 'accTypeDesc'],
			data : [{
				"accType" : "C",
				"accTypeDesc" : "CHECKING"
			}, {
				"accType" : "S",
				"accTypeDesc" : "SAVINGS"
			}]
		},

		stateW4ComboList : {
			fields : [{
				name : 'abbreviation',
				type : 'string'
			}, {
				name : 'effectiveDate',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getW4StateComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		/* Head Tax Opt Out store Starts */
		headTaxComboList : {
			fields : [{
				name : 'nonSymmetryTaxId',
				type : 'int'
			}, {
				name : 'taxTypeDescription',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'nonSymmetryTaxController/getHeadTaxComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		eorEmployeeHeadTaxOptOutList : {
			model : 'CapsPay.model.eor.EorEmployeeHeadTaxOptOut',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeHeadTaxOptOutList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		/* Head Tax Opt Out store ends */

		/* TrustFund store Starts */
		eorEmployeeTrustFundListTab : {
			model : 'CapsPay.model.eor.EorEmployeeMinorTrustFund',
			autoLoad : false,
			// autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeMinorTrustFundListByEorEmployeeId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		minorTrustFundComboList : {
			model : 'CapsPay.model.eor.MinorTrustFund',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getMinorTrustComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		eorEmployeeMinorTrustFundNoteList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		/* TrustFund store ends */
		
		// for State combo list
		eorGarnishmentStateList : {
			model : 'CapsPay.model.common.State',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/eorGarnishmentStateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},		
		// for Emergency Contact State combo list
		EmergencyContactstateComboList : {
			fields : ['state', 'iso', 'name'],
			data : [{
				"state" : "AL",
				"iso" : "US",
				"name" : "ALABAMA"
			}, {
				"state" : "AK",
				"iso" : "US",
				"name" : "ALASKA"
			}, {
				"state" : "AS",
				"iso" : "US",
				"name" : "AMERICAN SAMOA"
			}, {
				"state" : "AZ",
				"iso" : "US",
				"name" : "ARIZONA"
			}, {
				"state" : "AR",
				"iso" : "US",
				"name" : "ARKANSAS"
			}, {
				"state" : "CA",
				"iso" : "US",
				"name" : "CALIFORNIA"
			}, {
				"state" : "CO",
				"iso" : "US",
				"name" : "COLORADO"
			}, {
				"state" : "CT",
				"iso" : "US",
				"name" : "CONNECTICUT"
			}, {
				"state" : "DE",
				"iso" : "US",
				"name" : "DELAWARE"
			}, {
				"state" : "DC",
				"iso" : "US",
				"name" : "DISTRICT OF COLUMBIA"
			}, {
				"state" : "FM",
				"iso" : "US",
				"name" : "FEDERATED STATES OF MICRONESIA"
			}, {
				"state" : "FL",
				"iso" : "US",
				"name" : "FLORIDA"
			}, {
				"state" : "GA",
				"iso" : "US",
				"name" : "GEORGIA"
			}, {
				"state" : "GU",
				"iso" : "US",
				"name" : "GUAM"
			}, {
				"state" : "HI",
				"iso" : "US",
				"name" : "HAWAII"
			}, {
				"state" : "ID",
				"iso" : "US",
				"name" : "IDAHO"
			}, {
				"state" : "IL",
				"iso" : "US",
				"name" : "ILLINOIS"
			}, {
				"state" : "IN",
				"iso" : "US",
				"name" : "INDIANA"
			}, {
				"state" : "IA",
				"iso" : "US",
				"name" : "IOWA"
			}, {
				"state" : "KS",
				"iso" : "US",
				"name" : "KANSAS"
			}, {
				"state" : "KY",
				"iso" : "US",
				"name" : "KENTUCKY"
			}, {
				"state" : "LA",
				"iso" : "US",
				"name" : "LOUISIANA"
			}, {
				"state" : "ME",
				"iso" : "US",
				"name" : "MAINE"
			}, {
				"state" : "MH",
				"iso" : "US",
				"name" : "MARSHALL ISLANDS"
			}, {
				"state" : "MD",
				"iso" : "US",
				"name" : "MARYLAND"
			}, {
				"state" : "MA",
				"iso" : "US",
				"name" : "MASSACHUSETTS"
			}, {
				"state" : "MI",
				"iso" : "US",
				"name" : "MICHIGAN"
			}, {
				"state" : "MN",
				"iso" : "US",
				"name" : "MINNESOTA"
			}, {
				"state" : "MS",
				"iso" : "US",
				"name" : "MISSISSIPPI"
			}, {
				"state" : "MO",
				"iso" : "US",
				"name" : "MISSOURI"
			}, {
				"state" : "MT",
				"iso" : "US",
				"name" : "MONTANA"
			}, {
				"state" : "NE",
				"iso" : "US",
				"name" : "NEBRASKA"
			}, {
				"state" : "NV",
				"iso" : "US",
				"name" : "NEVADA"
			}, {
				"state" : "NH",
				"iso" : "US",
				"name" : "NEW HAMPSHIRE"
			}, {
				"state" : "NJ",
				"iso" : "US",
				"name" : "NEW JERSEY"
			}, {
				"state" : "NM",
				"iso" : "US",
				"name" : "NEW MEXICO"
			}, {
				"state" : "NY",
				"iso" : "US",
				"name" : "NEW YORK"
			}, {
				"state" : "NC",
				"iso" : "US",
				"name" : "NORTH CAROLINA"
			}, {
				"state" : "ND",
				"iso" : "US",
				"name" : "NORTH DAKOTA"
			}, {
				"state" : "MP",
				"iso" : "US",
				"name" : "NORTHERN MARIANA ISLANDS"
			}, {
				"state" : "OH",
				"iso" : "US",
				"name" : "OHIO"
			}, {
				"state" : "OK",
				"iso" : "US",
				"name" : "OKLAHOMA"
			}, {
				"state" : "OR",
				"iso" : "US",
				"name" : "OREGON"
			}, {
				"state" : "PW",
				"iso" : "US",
				"name" : "PALAU"
			}, {
				"state" : "PA",
				"iso" : "US",
				"name" : "PENNSYLVANIA"
			}, {
				"state" : "PR",
				"iso" : "US",
				"name" : "PUERTO RICO"
			}, {
				"state" : "RI",
				"iso" : "US",
				"name" : "RHODE ISLAND"
			}, {
				"state" : "SC",
				"iso" : "US",
				"name" : "SOUTH CAROLINA"
			}, {
				"state" : "SD",
				"iso" : "US",
				"name" : "SOUTH DAKOTA"
			}, {
				"state" : "TN",
				"iso" : "US",
				"name" : "TENNESSEE"
			}, {
				"state" : "TX",
				"iso" : "US",
				"name" : "TEXAS"
			}, {
				"state" : "UT",
				"iso" : "US",
				"name" : "UTAH"
			}, {
				"state" : "VT",
				"iso" : "US",
				"name" : "VERMONT"
			}, {
				"state" : "VI",
				"iso" : "US",
				"name" : "VIRGIN ISLANDS"
			}, {
				"state" : "VA",
				"iso" : "US",
				"name" : "VIRGINIA"
			}, {
				"state" : "WA",
				"iso" : "US",
				"name" : "WASHINGTON"
			}, {
				"state" : "WV",
				"iso" : "US",
				"name" : "WEST VIRGINIA"
			}, {
				"state" : "WI",
				"iso" : "US",
				"name" : "WISCONSIN"
			}, {
				"state" : "WY",
				"iso" : "US",
				"name" : "WYOMING"
			},
			// CANADIAN
			{
				"state" : "AB",
				"iso" : "CA",
				"name" : "ALBERTA"
			}, {
				"state" : "BC",
				"iso" : "CA",
				"name" : "BRITISH"
			}, {
				"state" : "MB",
				"iso" : "CA",
				"name" : "MANITOBA"
			}, {
				"state" : "NB",
				"iso" : "CA",
				"name" : "NEW BRUNSWICK"
			}, {
				"state" : "NL",
				"iso" : "CA",
				"name" : "NEWFOUNDLAND AND LABRADOR"
			}, {
				"state" : "NT",
				"iso" : "CA",
				"name" : "NORTHWEST TERRITORIES"
			}, {
				"state" : "NS",
				"iso" : "CA",
				"name" : "NOVA SCOTIA"
			}, {
				"state" : "NU",
				"iso" : "CA",
				"name" : "NUNAVUT"
			}, {
				"state" : "PE",
				"iso" : "CA",
				"name" : "PRINCE EDWARD ISLAND"
			}, {
				"state" : "SK",
				"iso" : "CA",
				"name" : "SASKATCHEWAN"
			}, {
				"state" : "ON",
				"iso" : "CA",
				"name" : "ONTARIO"
			}, {
				"state" : "QC",
				"iso" : "CA",
				"name" : "QUEBEC"
			}, {
				"state" : "YT",
				"iso" : "CA",
				"name" : "YUKON"
			}]
		},		
		// For Employee Relationship List
		employeeRelationList : {
			fields : ['relationId', 'relationName'],
			data : [{
				"relationId" : "SPOUSE",
				"relationName" : "Spouse"
			}, {
				"relationId" : "PARENT",
				"relationName" : "Parent"
			}, {
				"relationId" : "CHILD",
				"relationName" : "Child"
			}, {
				"relationId" : "AGENT",
				"relationName" : "Agent"
			},{
				"relationId" : "SIBLING",
				"relationName" : "Sibling"
			},{
				"relationId" : "EXTERNALFAMILY",
				"relationName" : "External Family"
			},{
				"relationId" : "FAMILYINLAW",
				"relationName" : "Family-in-Law"
			},{
				"relationId" : "OTHER",
				"relationName" : "Other"
			}]
		},
		
		stateComboTrustFundList : {
			fields : ['state', 'iso', 'name'],
			data : [{
				"state" : "AL",
				"iso" : "US",
				"name" : "ALABAMA"
			}, {
				"state" : "AK",
				"iso" : "US",
				"name" : "ALASKA"
			}, {
				"state" : "AS",
				"iso" : "US",
				"name" : "AMERICAN SAMOA"
			}, {
				"state" : "AZ",
				"iso" : "US",
				"name" : "ARIZONA"
			}, {
				"state" : "AR",
				"iso" : "US",
				"name" : "ARKANSAS"
			}, {
				"state" : "CA",
				"iso" : "US",
				"name" : "CALIFORNIA"
			}, {
				"state" : "CO",
				"iso" : "US",
				"name" : "COLORADO"
			}, {
				"state" : "CT",
				"iso" : "US",
				"name" : "CONNECTICUT"
			}, {
				"state" : "DE",
				"iso" : "US",
				"name" : "DELAWARE"
			}, {
				"state" : "DC",
				"iso" : "US",
				"name" : "DISTRICT OF COLUMBIA"
			}, {
				"state" : "FM",
				"iso" : "US",
				"name" : "FEDERATED STATES OF MICRONESIA"
			}, {
				"state" : "FL",
				"iso" : "US",
				"name" : "FLORIDA"
			}, {
				"state" : "GA",
				"iso" : "US",
				"name" : "GEORGIA"
			}, {
				"state" : "GU",
				"iso" : "US",
				"name" : "GUAM"
			}, {
				"state" : "HI",
				"iso" : "US",
				"name" : "HAWAII"
			}, {
				"state" : "ID",
				"iso" : "US",
				"name" : "IDAHO"
			}, {
				"state" : "IL",
				"iso" : "US",
				"name" : "ILLINOIS"
			}, {
				"state" : "IN",
				"iso" : "US",
				"name" : "INDIANA"
			}, {
				"state" : "IA",
				"iso" : "US",
				"name" : "IOWA"
			}, {
				"state" : "KS",
				"iso" : "US",
				"name" : "KANSAS"
			}, {
				"state" : "KY",
				"iso" : "US",
				"name" : "KENTUCKY"
			}, {
				"state" : "LA",
				"iso" : "US",
				"name" : "LOUISIANA"
			}, {
				"state" : "ME",
				"iso" : "US",
				"name" : "MAINE"
			}, {
				"state" : "MH",
				"iso" : "US",
				"name" : "MARSHALL ISLANDS"
			}, {
				"state" : "MD",
				"iso" : "US",
				"name" : "MARYLAND"
			}, {
				"state" : "MA",
				"iso" : "US",
				"name" : "MASSACHUSETTS"
			}, {
				"state" : "MI",
				"iso" : "US",
				"name" : "MICHIGAN"
			}, {
				"state" : "MN",
				"iso" : "US",
				"name" : "MINNESOTA"
			}, {
				"state" : "MS",
				"iso" : "US",
				"name" : "MISSISSIPPI"
			}, {
				"state" : "MO",
				"iso" : "US",
				"name" : "MISSOURI"
			}, {
				"state" : "MT",
				"iso" : "US",
				"name" : "MONTANA"
			}, {
				"state" : "NE",
				"iso" : "US",
				"name" : "NEBRASKA"
			}, {
				"state" : "NV",
				"iso" : "US",
				"name" : "NEVADA"
			}, {
				"state" : "NH",
				"iso" : "US",
				"name" : "NEW HAMPSHIRE"
			}, {
				"state" : "NJ",
				"iso" : "US",
				"name" : "NEW JERSEY"
			}, {
				"state" : "NM",
				"iso" : "US",
				"name" : "NEW MEXICO"
			}, {
				"state" : "NY",
				"iso" : "US",
				"name" : "NEW YORK"
			}, {
				"state" : "NC",
				"iso" : "US",
				"name" : "NORTH CAROLINA"
			}, {
				"state" : "ND",
				"iso" : "US",
				"name" : "NORTH DAKOTA"
			}, {
				"state" : "MP",
				"iso" : "US",
				"name" : "NORTHERN MARIANA ISLANDS"
			}, {
				"state" : "OH",
				"iso" : "US",
				"name" : "OHIO"
			}, {
				"state" : "OK",
				"iso" : "US",
				"name" : "OKLAHOMA"
			}, {
				"state" : "OR",
				"iso" : "US",
				"name" : "OREGON"
			}, {
				"state" : "PW",
				"iso" : "US",
				"name" : "PALAU"
			}, {
				"state" : "PA",
				"iso" : "US",
				"name" : "PENNSYLVANIA"
			}, {
				"state" : "PR",
				"iso" : "US",
				"name" : "PUERTO RICO"
			}, {
				"state" : "RI",
				"iso" : "US",
				"name" : "RHODE ISLAND"
			}, {
				"state" : "SC",
				"iso" : "US",
				"name" : "SOUTH CAROLINA"
			}, {
				"state" : "SD",
				"iso" : "US",
				"name" : "SOUTH DAKOTA"
			}, {
				"state" : "TN",
				"iso" : "US",
				"name" : "TENNESSEE"
			}, {
				"state" : "TX",
				"iso" : "US",
				"name" : "TEXAS"
			}, {
				"state" : "UT",
				"iso" : "US",
				"name" : "UTAH"
			}, {
				"state" : "VT",
				"iso" : "US",
				"name" : "VERMONT"
			}, {
				"state" : "VI",
				"iso" : "US",
				"name" : "VIRGIN ISLANDS"
			}, {
				"state" : "VA",
				"iso" : "US",
				"name" : "VIRGINIA"
			}, {
				"state" : "WA",
				"iso" : "US",
				"name" : "WASHINGTON"
			}, {
				"state" : "WV",
				"iso" : "US",
				"name" : "WEST VIRGINIA"
			}, {
				"state" : "WI",
				"iso" : "US",
				"name" : "WISCONSIN"
			}, {
				"state" : "WY",
				"iso" : "US",
				"name" : "WYOMING"
			}]
		}
	/* declaration end */
	}
});