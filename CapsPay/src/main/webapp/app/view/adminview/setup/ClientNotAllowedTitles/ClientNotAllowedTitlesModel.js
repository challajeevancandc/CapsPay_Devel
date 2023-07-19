/**
 * 
 */
Ext.define('CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitlesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-clientnotallowedtitles-viewmodel',
	requires : ['CapsPay.model.setup.ClientNotAllowedTitle', 'CapsPay.model.setup.Contracts'],
	stores : {
		setupClientNotAllowedTitlesList : {
			model : 'CapsPay.model.setup.ClientNotAllowedTitle',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientNotAllowedTitlesController/getClientNotAllowedTitlesList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		getContractList : {
			model : 'CapsPay.model.setup.ClientNotAllowedTitle',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientNotAllowedTitlesController/getContractComboList',
				extraParams : {
					filterByParam : 'deleted',
					orderByParam1 : 'contractName',
					orderByParam2 : 'contractType',
				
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
		
		
	}
});