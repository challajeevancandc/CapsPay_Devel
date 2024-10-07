/**
 * This class is the view model for the NonSymTaxLocation detail view of system section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.system-nonsymmetrytax-viewmodel',
	requires : ['CapsPay.model.system.NonSymmetryTax', 'CapsPay.model.common.TaxType', 'CapsPay.model.system.NonSymmetryTaxClient'],
	stores : {
		systemNonSymmetryTaxList : {
			model : 'CapsPay.model.system.NonSymmetryTax',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'nonSymmetryTaxController/getNonSymmetryTaxList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		systemNonSymmetryTaxClientList : {
			model : 'CapsPay.model.system.NonSymmetryTaxClient',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'nonSymmetryTaxController/getNonSymmetryTaxClientListForTax',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		taxTypeCombolist : {
			model : 'CapsPay.model.common.TaxType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'taxTypeController/getTaxTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		employeeTypelist : {
			model : 'CapsPay.model.common.EmployeeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		workersCompensationCombolist : {
			model : 'CapsPay.model.system.WcType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'wcTypeController/getWcTypeComboListByContractType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Calc By Combo list
		calcByList : {
			fields : ['calcByValue', 'calcByDescription'],
			data : [{
				"calcByValue" : "P",
				"calcByDescription" : "Percentage"
			}, {
				"calcByValue" : "F",
				"calcByDescription" : "Flat"
			}, {
				"calcByValue" : "H",
				"calcByDescription" : "Hour"
			}
			// ...
			]
		},

		// for Calc On Combo list
		calcOnList : {
			fields : ['calcOnValue', 'calcOnDescription'],
			data : [{
				"calcOnValue" : "A",
				"calcOnDescription" : "All Locations"
			}, {
				"calcOnValue" : "RS",
				"calcOnDescription" : "Resident State"
			}, {
				"calcOnValue" : "RL",
				"calcOnDescription" : "Resident Locality"
			}, {
				"calcOnValue" : "RC",
				"calcOnDescription" : "Resident City"
			}, {
				"calcOnValue" : "RO",
				"calcOnDescription" : "Resident County"
			}, {
				"calcOnValue" : "NS",
				"calcOnDescription" : "Non Resident State"
			}, {
				"calcOnValue" : "NL",
				"calcOnDescription" : "Non Resident Locality"
			}, {
				"calcOnValue" : "NC",
				"calcOnDescription" : "Non Resident City"
			}, {
				"calcOnValue" : "NO",
				"calcOnDescription" : "Non Resident County"
			}
			// ...
			]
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
		employeeCitizenStatusList : {
			fields : ['citizenId', 'citizenDes'],
			data : [{
				"citizenId" : "C",//1
				"citizenDes" : "Citizen"
			}, {
				"citizenId" : "G",//3
				"citizenDes" : "Green Card"
			}, {
				"citizenId" : "A",//4
				"citizenDes" : "Non-res alien"
			}, {
				"citizenId" : "N",//2
				"citizenDes" : "Non-citizen"
			}]
		}
	}

});