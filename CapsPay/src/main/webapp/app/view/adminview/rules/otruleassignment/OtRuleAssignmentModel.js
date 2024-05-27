Ext.define('CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.OtRuleAssignment', 'CapsPay.model.setup.Contracts'],
	alias : 'viewmodel.rules-otruleassignment-viewmodel',
	stores : {
		/* OT Rule Assignment store declaration */
		otRuleAssignmentList : {
			model : 'CapsPay.model.rules.OtRuleAssignment',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'otRuleAssignmentController/getOTRuleAssignmentList',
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
		// OTRules combo list
		otRulesComboList : {
			model : 'CapsPay.model.rules.OtRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'otRulesController/getOtRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// dayType combo list
		dayTypeComboList : {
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
		dayTypeStatusComboList : {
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
		// Holiday combo list
		holidayComboList : {
			model : 'CapsPay.model.setup.UnionHoliday',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'unionHolidayController/getUnionHolidayCombo',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Day Number Combo list
		dayOfWeekComboList : {
			fields : ['dayOfWeek', 'dayOfWeekDescription'],
			data : [{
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
				"dayOfWeekDescription" : "Thursday"
			}, {
				"dayOfWeek" : "6",
				"dayOfWeekDescription" : "Friday"
			}, {
				"dayOfWeek" : "7",
				"dayOfWeekDescription" : "Saturday"
			}]
		},
		hourlyPayRateComboList : {
			fields : ['hourlyPayRateCode', 'hourlyPayRateDescription'],
			data : [{
				"hourlyPayRateCode" : "GEMW1.5",
				"hourlyPayRateDescription" : "Greater than or Equal to Min.Wage Multiply 1.5"
			}, {
				"hourlyPayRateCode" : "LMW1.5",
				"hourlyPayRateDescription" : "Less than Min Wage Multiply 1.5"
			}]
		}
	/* declaration end */
	}
});