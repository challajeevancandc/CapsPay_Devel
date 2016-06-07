/**
 * Admin's rules - Rest Violation Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.RestViolationRuleAssignment', 'CapsPay.model.setup.Contracts' ],
	alias : 'viewmodel.rules-restviolationruleassignment-viewmodel',
	stores : {
		/* RestViolationRuleAssignment store declaration */
		restViolationRuleAssignmentList : {
			model : 'CapsPay.model.rules.RestViolationRuleAssignment',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'restViolationRuleAssignmentController/getRestViolationRuleAssignmentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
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
		
		//  union Local Combo 
		contractUnionComboListByContractId : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// schedule combo
		contractUnionScheduleComboListByUnionId : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleController/getContractUnionScheduleComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// occ code combo
		contractUnionScheduleOccupationComboListByScheduleId : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by BUDGET
		budgetList : {
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	lookupName:'BUDGET'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		// special rule Combo
		specialRuleComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'PROJECT-SPECIAL-RULE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Project category combo
		projectCategoryComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'PROJECT-CATEGORY'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Work zone Combo
		workZoneComboList : {
			model : 'CapsPay.model.system.WorkZone',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workZoneController/getWorkZoneComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//Day Of Week Combo
		dayOfWeekComboList : {
			fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
			data : [ {
				"dayOfWeek" : "6",
				"dayOfWeekDescription" : "Friday"
			},{
				"dayOfWeek" : "7",
				"dayOfWeekDescription" : "Saturday"
			}, {
				"dayOfWeek" : "1",
				"dayOfWeekDescription" : "Sunday"
			},{
				"dayOfWeek" : "H",
				"dayOfWeekDescription" : "Holiday"
			} ]
		},
		// Rest Violation Rules combo list
		restViolationRulesComboList : {
			model : 'CapsPay.model.rules.RestViolationRules',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'restViolationRulesController/getRestViolationRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});