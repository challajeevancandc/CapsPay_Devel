/**
 * Eor - Tax Payment detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-taxpayment-viewmodel',
	requires : ['CapsPay.model.eor.TaxPayment'],
	stores : {
		taxPaymentList : {
			model : 'CapsPay.model.eor.TaxPayment',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'taxPaymentController/getTaxPaymentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		bankAccountComboList : {
			model : 'CapsPay.model.eor.BankAccount',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'bankAccountController/getBankAccountComboListAP',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Prod List
		taxUSStateComboList : {
			fields : ['usState', 'description'],
			data : [{
				"usState" : "FED",
				"description" : ""
			}, {
				"usState" : "CANADA",
				"description" : "CANADA"
			}, {
				"usState" : "AL",
				"description" : "ALABAMA"
			}, {
				"usState" : "AK",
				"description" : "ALASKA"
			}, {
				"usState" : "AS",
				"description" : "AMERICAN SAMOA"
			}, {
				"usState" : "AZ",
				"description" : "ARIZONA"
			}, {
				"usState" : "AR",
				"description" : "ARKANSAS"
			}, {
				"usState" : "CA",
				"description" : "CALIFORNIA"
			}, {
				"usState" : "CO",
				"description" : "COLORADO"
			}, {
				"usState" : "CT",
				"description" : "CONNECTICUT"
			}, {
				"usState" : "DE",
				"description" : "DELAWARE"
			}, {
				"usState" : "DC",
				"description" : "DISTRICT OF COLUMBIA"
			}, {
				"usState" : "FM",
				"description" : "FEDERATED STATES OF MICRONESIA"
			}, {
				"usState" : "FL",
				"description" : "FLORIDA"
			}, {
				"usState" : "GA",
				"description" : "GEORGIA"
			}, {
				"usState" : "GU",
				"description" : "GUAM"
			}, {
				"usState" : "HI",
				"description" : "HAWAII"
			}, {
				"usState" : "ID",
				"description" : "IDAHO"
			}, {
				"usState" : "IL",
				"description" : "ILLINOIS"
			}, {
				"usState" : "IN",
				"description" : "INDIANA"
			}, {
				"usState" : "IA",
				"description" : "IOWA"
			}, {
				"usState" : "KS",
				"description" : "KANSAS"
			}, {
				"usState" : "KY",
				"description" : "KENTUCKY"
			}, {
				"usState" : "LA",
				"description" : "LOUISIANA"
			}, {
				"usState" : "ME",
				"description" : "MAINE"
			}, {
				"usState" : "MH",
				"description" : "MARSHALL ISLANDS"
			}, {
				"usState" : "MD",
				"description" : "MARYLAND"
			}, {
				"usState" : "MA",
				"description" : "MASSACHUSETTS"
			}, {
				"usState" : "MI",
				"description" : "MICHIGAN"
			}, {
				"usState" : "MN",
				"description" : "MINNESOTA"
			}, {
				"usState" : "MS",
				"description" : "MISSISSIPPI"
			}, {
				"usState" : "MO",
				"description" : "MISSOURI"
			}, {
				"usState" : "MT",
				"description" : "MONTANA"
			}, {
				"usState" : "NE",
				"description" : "NEBRASKA"
			}, {
				"usState" : "NV",
				"description" : "NEVADA"
			}, {
				"usState" : "NH",
				"description" : "NEW HAMPSHIRE"
			}, {
				"usState" : "NJ",
				"description" : "NEW JERSEY"
			}, {
				"usState" : "NM",
				"description" : "NEW MEXICO"
			}, {
				"usState" : "NY",
				"description" : "NEW YORK"
			}, {
				"usState" : "NC",
				"description" : "NORTH CAROLINA"
			}, {
				"usState" : "ND",
				"description" : "NORTH DAKOTA"
			}, {
				"usState" : "MP",
				"description" : "NORTHERN MARIANA ISLANDS"
			}, {
				"usState" : "OH",
				"description" : "OHIO"
			}, {
				"usState" : "OK",
				"description" : "OKLAHOMA"
			}, {
				"usState" : "OR",
				"description" : "OREGON"
			}, {
				"usState" : "PW",
				"description" : "PALAU"
			}, {
				"usState" : "PA",
				"description" : "PENNSYLVANIA"
			}, {
				"usState" : "PR",
				"description" : "PUERTO RICO"
			}, {
				"usState" : "RI",
				"description" : "RHODE ISLAND"
			}, {
				"usState" : "SC",
				"description" : "SOUTH CAROLINA"
			}, {
				"usState" : "SD",
				"description" : "SOUTH DAKOTA"
			}, {
				"usState" : "TN",
				"description" : "TENNESSEE"
			}, {
				"usState" : "TX",
				"description" : "TEXAS"
			}, {
				"usState" : "UT",
				"description" : "UTAH"
			}, {
				"usState" : "VT",
				"description" : "VERMONT"
			}, {
				"usState" : "VI",
				"description" : "VIRGIN ISLANDS"
			}, {
				"usState" : "VA",
				"description" : "VIRGINIA"
			}, {
				"usState" : "WA",
				"description" : "WASHINGTON"
			}, {
				"usState" : "WV",
				"description" : "WEST VIRGINIA"
			}, {
				"usState" : "WI",
				"description" : "WISCONSIN"
			}, {
				"usState" : "WY",
				"description" : "WYOMING"
			}
			// ...
			]
		},
		checkTypeList : {
			fields : [{
				name : 'type'
			}, {
				name : 'name'
			}],
			data : [{
				type : 'C',
				name : 'AP Check'
			}, {
				type : 'E',
				name : 'EFT'
			}]
		},
		// for Prod List
		taxYearList : {
			fields : ['taxYear', 'year'],
			data : [{
				"taxYear" : "2013",
				"year" : ""
			}, {
				"taxYear" : "2014",
				"year" : ""
			}, {
				"taxYear" : "2015",
				"year" : ""
			}, {
				"taxYear" : "2016",
				"year" : ""
			}, {
				"taxYear" : "2017",
				"year" : ""
			}, {
				"taxYear" : "2018",
				"year" : ""
			}, {
				"taxYear" : "2019",
				"year" : ""
			}, {
				"taxYear" : "2020",
				"year" : ""
			}, {
				"taxYear" : "2021",
				"year" : ""
			}, {
				"taxYear" : "2022",
				"year" : ""
			}, {
				"taxYear" : "2023",
				"year" : ""
			},{
				"taxYear" : "2024",
				"year" : ""
			},{
				"taxYear" : "2025",
				"year" : ""
			}, {
                "taxYear" : "2026",
                "year" : ""
            }]
		}
	}

});