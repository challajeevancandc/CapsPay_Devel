/**
 * This class is the view model for the meal penalty rule assignment view of the
 * application.
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.MPRuleAssignment' ],
	alias : 'viewmodel.rules-mpruleassignment-viewmodel',
	stores : {
		/* MP Rules store declaration */
		assignedMPRulesList : {
			model : 'CapsPay.model.rules.MPRuleAssignment',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : '',//CapsPay.util.Helper.getServicePath() + 'AssignedMPRules.json',
				reader : {
					type : 'json',
					rootProperty : '' //'AssignedMPRules'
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
		}
	/* declaration end */
	}
});