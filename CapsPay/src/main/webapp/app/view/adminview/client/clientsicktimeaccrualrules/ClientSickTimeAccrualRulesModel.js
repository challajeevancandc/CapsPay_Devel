/**
 * Admin's client - Client Sick Time Accrual Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.client.ClientSickTimeAccrualRules'],
	alias : 'viewmodel.client-clientsicktimeaccrualrules-viewmodel',
	stores : {
		/* ClientSickTimeAccrualRules store declaration */
		clientSickTimeAccrualRulesList : {
			model : 'CapsPay.model.client.ClientSickTimeAccrualRules',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientSickTimeAccrualRulesController/getClientSickTimeAccrualRulesList',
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