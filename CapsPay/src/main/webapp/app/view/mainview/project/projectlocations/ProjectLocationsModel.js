/**
 * This class is the view model for the ProjectLocations view of project section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-projectlocations-viewmodel',
	requires : ['CapsPay.model.project.ProjectLocations'],
	stores : {
		projectLocationsList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getProjectLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for location combo list
		locationComboList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getClientWorkLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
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
			}

			// ...
			]
		}
	}

});