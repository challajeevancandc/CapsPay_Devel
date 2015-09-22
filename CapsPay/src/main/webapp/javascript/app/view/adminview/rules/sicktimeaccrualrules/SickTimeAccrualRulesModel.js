/**
 * Admin's rules - Sick Time Accrual Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.SickTimeAccrualRules' ],
	alias : 'viewmodel.rules-sicktimeaccrualrules-viewmodel',
	stores : {
		/* SickTimeAccrualRules store declaration */
		sickTimeAccrualRulesList : {
			model : 'CapsPay.model.rules.SickTimeAccrualRules',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'sickTimeAccrualRulesController/getSickTimeAccrualRulesList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});