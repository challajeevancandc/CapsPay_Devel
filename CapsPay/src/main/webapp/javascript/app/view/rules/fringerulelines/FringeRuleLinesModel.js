/**
 * Admin's rules - Fringe Rule Lines viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.fringerulelines.FringeRuleLinesModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.FringeRuleLines' ],
	alias : 'viewmodel.rules-fringerulelines-viewmodel',
	stores : {
		/* FringeRuleLines store declaration */
		fringeRuleLinesList : {
			model : 'CapsPay.model.rules.FringeRuleLines',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});