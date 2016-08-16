/**
 * Admin's setup - contract-union-schedule-occupation-scale detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionscheduleoccupationscale-viewmodel',
	requires : ['CapsPay.model.setup.ContractUnionScheduleOccupationScale', 'CapsPay.model.setup.Contracts'],
	stores : {
		setupContractUnionScheduleOccupationScaleList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationScaleController/getContractUnionScheduleOccupationScaleList',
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

		rateUnitList : {
			fields : ['rateUnits', 'rateUnitDescription'],
			data : [{
				"rateUnits" : "H",
				"rateUnitDescription" : "Hourly"
			}, {
				"rateUnits" : "D",
				"rateUnitDescription" : "Daily"
			}, {
				"rateUnits" : "W",
				"rateUnitDescription" : "Weekly"
			}
			// ...
			]
		}

	}

});