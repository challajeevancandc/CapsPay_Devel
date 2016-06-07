/**
 * Admin's rules - Change Of Day Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ChangeOfDayAssignment', 'CapsPay.model.setup.Contracts' ],
	alias : 'viewmodel.rules-changeofdayassignment-viewmodel',
	stores : {
		/* ChangeOfDayAssignment store declaration */
		changeOfDayAssignmentList : {
			model : 'CapsPay.model.rules.ChangeOfDayAssignment',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'changeOfDayAssignmentController/getChangeOfDayAssignmentList',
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
//							autoDestroy : true,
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
		budgetList:{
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
		dayOfWeekComboList : {
			fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
			data : [ {
				"dayOfWeek" : "6",
				"dayOfWeekDescription" : "Friday"
			}, {
				"dayOfWeek" : "7",
				"dayOfWeekDescription" : "Saturday"
			},
			{
				"dayOfWeek" : "1",
				"dayOfWeekDescription" : "Sunday"
			},
			{
				"dayOfWeek" : "H",
				"dayOfWeekDescription" : "Holiday"
			},
			{
				"dayOfWeek" : "DPH",
				"dayOfWeekDescription" : "Day Prior to Holiday"
			}
			// ...
			]
		},
		// Change of Day combo list
		changeOfDayList : {
			model : 'CapsPay.model.rules.ChangeOfDay',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'changeOfDayController/getChangeOfDayComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
		}
	});