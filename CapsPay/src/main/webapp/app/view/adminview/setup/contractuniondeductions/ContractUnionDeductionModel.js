/**
 * This class is the view model for the set up contract-union-deduction detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractuniondeduction-viewmodel',
	requires : ['CapsPay.model.setup.ContractUnionDeduction', 'CapsPay.model.setup.Contracts'],
	stores : {
		contractUnionDeductionList : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionDeductionController/getContractUnionDeductionList',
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
		deductionTypeComboList : {
			model : 'CapsPay.model.setup.DeductionType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'deductionTypeController/getDeductionTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// for Calculate By Combo list
		calculateByCmoboList : {
			fields : ['calculateByValue', 'calculateByDescription'],
			data : [{
				"calculateByValue" : "P",
				"calculateByDescription" : "Percentage"
			}, {
				"calculateByValue" : "F",
				"calculateByDescription" : "Flat"
			}
			// {"calculateByValue":"H", "calculateByDescription":"Hour"}
			// ...
			]
		},
		// for Calculate On Combo list
		calculateOnComboList : {
			fields : ['calculateOnValue', 'calculateOnDescription'],
			data : [{
				"calculateOnValue" : "G",
				"calculateOnDescription" : "Gross"
			}, {
				"calculateOnValue" : "TG",
				"calculateOnDescription" : "Taxable Gross"
			}, {
				"calculateOnValue" : "PG",
				"calculateOnDescription" : "Pensionable Gross"
			}, {
				"calculateOnValue" : "SG",
				"calculateOnDescription" : "Scale Gross"
			}, {
				"calculateOnValue" : "STG",
				"calculateOnDescription" : "Straight Time Gross"
			}, {
				"calculateOnValue" : "STH",
				"calculateOnDescription" : "Straight Time Hours"
			}, {
				"calculateOnValue" : "H",
				"calculateOnDescription" : "Hours"
			}, {
				"calculateOnValue" : "D",
				"calculateOnDescription" : "Day"
			}, {
				"calculateOnValue" : "F",
				"calculateOnDescription" : "Flat"
			}
			// ...
			]
		},

		inactiveReasonComboList : {
			fields : ['inactiveReasonValue', 'inactiveReasonDescription'],
			data : [{
				"inactiveReasonValue" : "TEMPORARY",
				"inactiveReasonDescription" : "Temporarily Suspended"
			}, {
				"inactiveReasonValue" : "COMPLETED",
				"inactiveReasonDescription" : "Completed"
			}, {
				"inactiveReasonValue" : "CANCELLED",
				"inactiveReasonDescription" : "Cancelled"
			}, {
				"inactiveReasonValue" : "BANKRUPTCY",
				"inactiveReasonDescription" : "Bankruptcy Order received"
			}

			// ...
			]
		},

		// for Deduction Pay (When to Deduct)Combo list
		whenToDeductionComboList : {
			fields : ['deductPayValue', 'deductPayDescription'],
			data : [{
				"deductPayValue" : "PC",
				"deductPayDescription" : "Per Pay Check"
			}, {
				"deductPayValue" : "AP",
				"deductPayDescription" : "Per Work Period"
			}
			// {"calculateByValue":"H", "calculateByDescription":"Hour"}
			// ...
			]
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
		}

	}

});