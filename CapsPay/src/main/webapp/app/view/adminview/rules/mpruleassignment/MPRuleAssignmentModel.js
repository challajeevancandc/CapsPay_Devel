/**
 * This class is the view model for the meal penalty rule assignment view of the application.
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.MPRuleAssignment', 'CapsPay.model.setup.Contracts'],
	alias : 'viewmodel.rules-mpruleassignment-viewmodel',
	stores : {
		/* MP Rules store declaration */
		assignedMPRulesList : {
			model : 'CapsPay.model.rules.MPRuleAssignment',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'mpRulesAssignmentController/getMPRuleAssignmentList',
				reader : {
					type : 'json',
					rootProperty : '' // 'AssignedMPRules'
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

		contractUnionComboListByContractId : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			// autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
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
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'BUDGET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by PROJECT-SPECIAL-RULE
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
		// Budget combo list from lookup by PROJECT-CATEGORY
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
		// dayType combo list
		dayTypeMPRuleComboList : {
			model : 'CapsPay.model.system.WorkStatus',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'workStatusController/getWorkStatusComboListForDayType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// dayType status combo list
		dayTypeStatusMPRuleComboList : {
			model : 'CapsPay.model.system.WorkStatus',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workStatusController/getWorkStatusComboListByStatus',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		dayOfWeekMPRuleComboList : {
			fields : ['dayOfWeek', 'dayOfWeekDescription'],
			data : [{
				"dayOfWeek" : "6",
				"dayOfWeekDescription" : "Friday"
			}, {
				"dayOfWeek" : "7",
				"dayOfWeekDescription" : "Saturday"
			}, {
				"dayOfWeek" : "1",
				"dayOfWeekDescription" : "Sunday"
			}, {
				"dayOfWeek" : "4",
				"dayOfWeekDescription" : "Holiday"
			}
			]
		},
		/* declaration end */
	},

});