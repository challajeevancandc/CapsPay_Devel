/**
 * Admin's client - Client Sick Time Accrual Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.PoolSickTimeAccrualRules'],
	alias : 'viewmodel.rules-poolsicktimeaccrualrules-viewmodel',
	stores : {
		/* ClientSickTimeAccrualRules store declaration */
		poolSickTimeAccrualRulesList : {
			model : 'CapsPay.model.rules.PoolSickTimeAccrualRules',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'poolSickTimeAccrualRulesController/getPoolSickTimeAccrualRulesList',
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
		}
	/* declaration end */
	}
});