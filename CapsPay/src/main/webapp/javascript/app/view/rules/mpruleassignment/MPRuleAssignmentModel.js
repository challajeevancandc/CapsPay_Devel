/**
 * This class is the view model for the meal penalty rule assignment view of the
 * application.
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.rules.mpruleassignment.MPRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.MPRules' ],
	alias : 'viewmodel.rules-mpruleassignment-viewmodel',
	stores : {
		/* MP Rules store declaration */
		assignedMPRulesList : {
			model : 'CapsPay.model.rules.MPRules',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath()
						+ 'AssignedMPRules.json',
				reader : {
					type : 'json',
					rootProperty : 'AssignedMPRules'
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
		// MPRules combo list
		mpRulesComboList : {
			model : 'CapsPay.model.rules.MPRules',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'mpRulesController/getMPRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		unionLocalList : {
			model : 'CapsPay.model.rules.MPRules',
			data : [ {
				"id" : "1",
				"value" : "100"
			} ]
		},
		scheduleList : {
			model : 'CapsPay.model.rules.MPRules',
			data : [ {
				"id" : "1",
				"value" : "default"
			} ]
		},
		occCodeList : {
			model : 'CapsPay.model.rules.MPRules',
			data : [ {
				"id" : "1",
				"value" : "AC1 - 1ST ASST CAMERA"
			}, {
				"id" : "2",
				"value" : "AC2 - 2ND ASST CAMERA"
			} ]
		},
		workStateList : {
			model : 'CapsPay.model.rules.MPRules',
			data : [ {
				"id" : "1",
				"value" : "CA"
			}, {
				"id" : "2",
				"value" : "AL"
			} ]
		},
		workZoneList : {
			model : 'CapsPay.model.rules.MPRules',
			data : [ {
				"id" : "1",
				"value" : "Studio"
			}, {
				"id" : "2",
				"value" : "Distant"
			}, {
				"id" : "3",
				"value" : "Drive-to"
			} ]
		},
		mealPenaltyRulesList : {
			model : 'CapsPay.model.rules.MPRules',
			data : [ {
				"id" : "1",
				"value" : "Any"
			}, {
				"id" : "2",
				"value" : "New Years Day"
			}, {
				"id" : "3",
				"value" : "Actual New Yr's Day"
			}, {
				"id" : "4",
				"value" : "Lincoln's Birthday"
			} ]
		},
		contractList : {
			model : 'CapsPay.model.rules.MPRules',
			remoteFilter : false,
			data : [ {
				"id" : "1",
				"value" : "ULTRA LOW BUDGET AGREEMENT"
			}, {
				"id" : "2",
				"value" : "100 - RADICAL - AWAY FORMS"
			}, {
				"id" : "3",
				"value" : "100-600E MVA2 (600 DUES) - $55,000 - $300,000"
			}, {
				"id" : "4",
				"value" : "16 COM - NEW CONTRACT"
			} ]
		}
	/* declaration end */
	}
});