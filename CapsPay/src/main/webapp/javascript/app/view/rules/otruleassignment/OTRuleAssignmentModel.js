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
		unionLocalList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"100-600E"}
			      ]
		},
		scheduleList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"default"}
			      ]
		},
		occCodeList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"AC1 - 1ST ASST CAMERA"},
			      {"id":"2","value":"AC2 - 2ND ASST CAMERA"}
			      ]
		},
		budgetList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"EXTREMELY LOW"},
			      {"id":"2","value":"LOW 1.5 - 4.0"},
			      {"id":"3","value":"LOW 4.0 - 6.9"}
			      ]
		},
		specialRuleList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"1.5X AFTER 12"},
			      {"id":"2","value":"1.5X AFTER 5 FOR PA"},
			      {"id":"3","value":"1.5X AFTER 6"}
			      ]
		},
		workStateList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"CA"},
			      {"id":"2","value":"AL"}
			      ]
		},
		projectCategoryList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
					{"id":"1","value":"COMMERCIAL"},
					{"id":"2","value":"EXTRAS"}
			      ]
		},
		workZoneList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"Studio"},
			      {"id":"2","value":"Distant"},
			      {"id":"3","value":"Drive-to"}
			      ]
		},
		prodList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"On"},
			      {"id":"2","value":"Off"}
			      ]
		},
		holidayList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"Any"},
			      {"id":"2","value":"New Years Day"},
			      {"id":"3","value":"Actual New Yr's Day"},
			      {"id":"4","value":"Lincoln's Birthday"}
			      ]
		},
		dayTypeList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"Cancellation"},
			      {"id":"2","value":"Cancellation AOG"},
			      {"id":"3","value":"Fitting"},
			      {"id":"4","value":"Interview"}
			      ]
		},
		dayNumberList:{
			model:'CapsPay.model.rules.OTRules',
			data:[
			      {"id":"1","value":"Days 1 - 5"},
			      {"id":"2","value":"Day 5"},
			      {"id":"3","value":"Day 6"},
			      {"id":"4","value":"Day 7"}
			      ]
		},
		contractList:{
			model:'CapsPay.model.rules.OTRules',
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