/**
 * Admin's setup - contract-union-schedule-occupation detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationModel',
{
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionscheduleoccupation-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionScheduleOccupation', 'CapsPay.model.setup.Contracts'],
	stores : {
		setupContractUnionScheduleOccupationList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationList',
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
//			autoDestroy : true,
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
		wcTypeComboList : {
			model : 'CapsPay.model.system.WcType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'wcTypeController/getWcTypeComboListByContractType',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});