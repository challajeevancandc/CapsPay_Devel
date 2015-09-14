/**
 * This class is the view model for the Main view of the application.
 */
Ext.define('CapsPay.view.main.MainModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.NavigationMenuList',
			'CapsPay.model.common.Country', 'CapsPay.model.common.State',
			'CapsPay.model.eor.Eor', 'CapsPay.model.setup.Contracts',
			'CapsPay.model.system.Location', 'CapsPay.model.setup.Office',
			'CapsPay.model.system.WorkStatus',
			'CapsPay.model.setup.BenefitGroup',
			'CapsPay.model.system.HolidayDefinition' ],
	alias : 'viewmodel.main',
	data : {
		name : 'CapsPay V4.3 Admin'
	},
	stores : {
		navigationMenuList : {
			type : 'tree',
			model : 'CapsPay.model.NavigationMenuList',
			autoLoad : true,
			rootVisible : false,
			defaultRootProperty : 'children',
			// defaultRootText:'Admin App',
			root : {
				text : 'CapsPay'
			},
			 proxy: {
		         type: 'ajax',
		         url:CapsPay.util.Helper.getServicePath()+'AdminAppMenuList.json',
		         reader: {
		             type: 'json',
		             rootProperty: 'children'
		         }
		     }
		},

		themesList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'ThemeList.json',
				reader : {
					type : 'json',
					rootProperty : 'Themes'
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
		stateList : {
			model : 'CapsPay.model.common.State',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getStateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for contract name combo list
		contractList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractComboList',
				extraParams : {
					filterByParam : 'deleted',
					orderByParam1 : 'contractName',
					orderByParam2 : 'contractType'

				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for contract type combo list
		contractTypeComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CONTRACT-TYPE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for location combo list
		locationCodeList : {
			model : 'CapsPay.model.system.Location',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'locationController/getLocationComboList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		// for office combo list
		officeList : {
			model : 'CapsPay.model.setup.Office',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'officeController/getOfficeComboList',
				extraParams:{
					isVirtualOffice : 0
				},
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		// for Work Status List By Distinct Status
		WorkStatusListByDistinctStatus : {
			model : 'CapsPay.model.system.WorkStatus',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'workStatusController/getWorkStatusComboListByDistinctStatus',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		// for BenefitGroup List
		benefitGroupList : {
			model : 'CapsPay.model.setup.BenefitGroup',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'benefitGroupController/getBenefitGroupComboList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		// for holiday definition combo list
		holidayList : {
			model : 'CapsPay.model.system.HolidayDefinition',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'holidayDefinitionController/getHolidayDefinitionComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Prod List
		prodList : {
			fields : [ 'prodValue', 'prodDescription' ],
			data : [ {
				"prodValue" : "On",
				"prodDescription" : "On Prod"
			}, {
				"prodValue" : "Off",
				"prodDescription" : "Off Prod"
			}
			// ...
			]
		},
		// for Day Number Combo list
		dayNumberList : {
			fields : [ 'dayNumber', 'description' ],
			data : [ {
				"dayNumber" : "5",
				"description" : "Days 1 - 5"
			}, {
				"dayNumber" : "5X",
				"description" : "Day 5"
			}, {
				"dayNumber" : "6",
				"description" : "Day 6"
			}, {
				"dayNumber" : "7",
				"description" : "Day 7"
			}
			// ...
			]
		},
		// for Day Number Combo list
		dayOfWeekList : {
			fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
			data : [ {
				"dayOfWeek" : "6",
				"dayOfWeekDescription" : "Friday"
			}, {
				"dayOfWeek" : "7",
				"dayOfWeekDescription" : "Saturday"
			}, {
				"dayOfWeek" : "1",
				"dayOfWeekDescription" : "Sunday"
			}, {
				"dayOfWeek" : "H",
				"dayOfWeekDescription" : "Holiday"
			}
			// ...
			]
		},
		// for Pay Code Combo list in consec day rules and consec day pay band
		payCodeList : {
			fields : [ 'payCode', 'payCodeDesc' ],
			data : [ {
				"payCode" : "NONE",
				"payCodeDesc" : "NONE  - No Pay"
			},{
				"payCode" : "GUAR",
				"payCodeDesc" : "GUAR  - Guaranteed Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "GUAR1",
				"payCodeDesc" : "GUAR1 - Guaranteed Hours all at 1X with Negotiated Rate"
			},{
				"payCode" : "GUA1P",
				"payCodeDesc" : "GUA1P - Guaranteed Hours all at 1X with Premium Rate"
			},{
				"payCode" : "MCALL",
				"payCodeDesc" : "MCALL - Minimum Call Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "MCALD",
				"payCodeDesc" : "MCALD - Minimum Call Hours using OT Grid of day"
			},{
				"payCode" : "MC1X",
				"payCodeDesc" : "MC1X  - Minimum Call Hours at 1X with Negotiated Rate"
			},{
				"payCode" : "HALF",
				"payCodeDesc" : "HALF  - Guaranteed Hours using OT Grid (Day 1 - 5) divided by 2 (Half Day)"
			},{
				"payCode" : "FLAT1",
				"payCodeDesc" : "FLAT1 - Entered Hours all at 1X"
			},{
				"payCode" : "FLATD",
				"payCodeDesc" : "FLATD - Entered Hours all at first OT Grid multiplier of day"
			},{
				"payCode" : "FLATG",
				"payCodeDesc" : "FLATG - Entered Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "WORK1",
				"payCodeDesc" : "WORK1 - Actual Hours all at 1X"
			},{
				"payCode" : "WORKD",
				"payCodeDesc" : "WORKD - Actual Hours using OT Grid of day"
			},{
				"payCode" : "WORKG",
				"payCodeDesc" : "WORKG - Actual Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "WG/3",
				"payCodeDesc" : "WG/3  - One Third of Weekly Guarantee"
			},{
				"payCode" : "WG/5",
				"payCodeDesc" : "WG/5  - One Fifth of Weekly Guarantee"
			},{
				"payCode" : "WG/6",
				"payCodeDesc" : "WG/6  - One Sixth of Weekly Guarantee"
			},{
				"payCode" : "WG/56",
				"payCodeDesc" : "WG/56 - One Fifth plus one Sixth of Weekly Guarantee"
			},{
				"payCode" : "WG/12",
				"payCodeDesc" : "WG/12 - One Twelve of Weekly Guarantee"
			}
			// ...
			]
		},
		//payRateSrc list in consec day rules and consec day pay band
		payRateSrcList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"Neg"},
			      {"id":"2","value":"Scale"}
			        ]
		},
		eorList : {
			model : 'CapsPay.model.eor.Eor',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'eorController/getEorComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
// TODO - add data, formulas and/or methods to support your view
});