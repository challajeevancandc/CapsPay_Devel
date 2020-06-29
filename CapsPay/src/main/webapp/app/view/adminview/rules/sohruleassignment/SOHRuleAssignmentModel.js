Ext.define('CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.SOHRuleAssignment', 'CapsPay.model.setup.Contracts'],
	alias : 'viewmodel.rules-sohruleassignment-viewmodel',
	stores : {
		/* SOH Rule Assignment store declaration */
		sohRuleAssignmentList : {
			model : 'CapsPay.model.rules.SOHRuleAssignment',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'sohRulesAssignmentController/getSOHRuleAssignmentList',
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
		// OTRules combo list
		sohRulesComboList : {
			model : 'CapsPay.model.rules.SOHRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'sohRulesController/getSOHRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		location : {
			fields : ['locationCode', 'description'],
			data : [{
				"locationCode" : "NY",
				"description" : "NY - NEW YORK"
			}, {
				"locationCode" : "NYC",
				"description" : "NYC - NEW YORK - NEW YORK CITY ONLY(5 BOROUGHS)"
			}]
		}
	/* declaration end */
	}
});