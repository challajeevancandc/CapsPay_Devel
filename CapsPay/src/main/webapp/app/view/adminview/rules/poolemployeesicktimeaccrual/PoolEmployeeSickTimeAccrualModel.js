/**
 * Admin's client - Client Sick Time Accrual Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.poolemployeesicktimeaccrual.PoolEmployeeSickTimeAccrualModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.PoolEmployeeSickTimeAccrual'],
	alias : 'viewmodel.rules-poolemployeesicktimeaccrual-viewmodel',
	stores : {
		/* ClientEmployeeSickTimeAccrual store declaration */
		poolEmployeeSickTimeAccrualList : {
			model : 'CapsPay.model.rules.PoolEmployeeSickTimeAccrual',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'poolEmployeeSickTimeAccrualController/getPoolEmployeeSickTimeAccrualList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		poolSickTimeAccrualRulesComboList : {
			model : 'CapsPay.model.rules.PoolEmployeeSickTimeAccrual',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'poolEmployeeSickTimeAccrualController/getRuleNameByPoolId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientSickTimePoolComboList : {
			model : 'CapsPay.model.rules.ClientSickTimePool',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientSickTimePoolController/getClientSickTimePoolComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		sickTimeAccrualRulesComboList : {
			model : 'CapsPay.model.rules.SickTimeAccrualRules',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'sickTimeAccrualRulesController/getSickTimeAccrualRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});