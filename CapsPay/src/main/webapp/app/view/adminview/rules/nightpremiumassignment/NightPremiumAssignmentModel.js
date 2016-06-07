/**
 * Admin's rules - Night Premium Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.NightPremiumAssignment', 'CapsPay.model.setup.Contracts' ],
	alias : 'viewmodel.rules-nightpremiumassignment-viewmodel',
	stores : {
		/* NightPremiumAssignment store declaration */
		nightPremiumAssignmentList : {
			model : 'CapsPay.model.rules.NightPremiumAssignment',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'nightPremiumAssignmentController/getNightPremiumAssignmentList',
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
		// Night Premium combo list
		nightPremiumComboList : {
			model : 'CapsPay.model.rules.NightPremium',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'nightPremiumController/getNightPremiumComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});