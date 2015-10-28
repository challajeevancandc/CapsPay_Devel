/**
 * Admin's rules - Fringe Rule viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.fringerule.FringeRuleModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.FringeRule' ],
	alias : 'viewmodel.rules-fringerule-viewmodel',
	stores : {
		/* FringeRule store declaration */
		fringeRuleList : {
			model : 'CapsPay.model.rules.FringeRule',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'fringeRuleController/getFringeRuleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});