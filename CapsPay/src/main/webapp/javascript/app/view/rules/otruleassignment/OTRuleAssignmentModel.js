/**
 * This class is the view model for the overtime rule assignment view  of the application.
 * @author kshahu
 */
Ext.define('CapsPay.view.rules.otruleassignment.OTRuleAssignmentModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.rules.OTRules'],
    alias: 'viewmodel.rules-otruleassignment-viewmodel',
	stores:{
		/*OT Rule Assignment store declaration*/
		otRuleAssignmentList:{
			model:'CapsPay.model.rules.OTRules',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:CapsPay.util.Helper.getServicePath()+'AssignedOTRules.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'AssignedOTRules'
		            }
		        }
		},
		
		// Budget combo list from lookup by BUDGET
		budgetList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					filterByParam : 'BUDGET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by PROJECT-SPECIAL-RULE
		specialRuleList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					filterByParam : 'PROJECT-SPECIAL-RULE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by PROJECT-CATEGORY
		projectCategoryList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					filterByParam : 'PROJECT-CATEGORY'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// OTRules combo list
		otRulesComboList : {
			model : 'CapsPay.model.rules.OTRules',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'otRulesController/getOTRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		unionLocalList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"100-600E"}
			      ]
		},
		scheduleList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"default"}
			      ]
		},
		occCodeList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"AC1 - 1ST ASST CAMERA"},
			      {"id":"2","value":"AC2 - 2ND ASST CAMERA"}
			      ]
		},
		workStateList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"CA"},
			      {"id":"2","value":"AL"}
			      ]
		},
		workZoneList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"Studio"},
			      {"id":"2","value":"Distant"},
			      {"id":"3","value":"Drive-to"}
			      ]
		},
		dayTypeList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"Cancellation"},
			      {"id":"2","value":"Cancellation AOG"},
			      {"id":"3","value":"Fitting"},
			      {"id":"4","value":"Interview"}
			      ]
		},
		
		// for Day Number Combo list
		dayOfWeekComboList : {
			fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
			data : [ {
				"dayOfWeek" : "1",
				"dayOfWeekDescription" : "Sunday"
			}, {
				"dayOfWeek" : "2",
				"dayOfWeekDescription" : "Monday"
			}, {
				"dayOfWeek" : "3",
				"dayOfWeekDescription" : "Tuesday"
			}, {
				"dayOfWeek" : "4",
				"dayOfWeekDescription" : "Wednesday"
			}, {
				"dayOfWeek" : "5",
				"dayOfWeekDescription" : "Thrusday"
			}, {
				"dayOfWeek" : "6",
				"dayOfWeekDescription" : "Friday"
			}, {
				"dayOfWeek" : "7",
				"dayOfWeekDescription" : "Saturday"
			}
			// ...
			]
		},
		contractList:{
			fields : [ 'id', 'value' ],
			remoteFilter:false,
			data:[
			      {"id":"1","value":"ULTRA LOW BUDGET AGREEMENT"},
			      {"id":"2","value":"100 - RADICAL - AWAY FORMS"},
			      {"id":"3","value":"100-600E MVA2 (600 DUES) - $55,000 - $300,000"},
			      {"id":"4","value":"16 COM - NEW CONTRACT"}
			      ]
		}
		/*declaration end*/
	}
});