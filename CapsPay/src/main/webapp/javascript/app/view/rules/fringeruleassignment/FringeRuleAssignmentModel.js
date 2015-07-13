/**
 * Admin's rules - Fringe Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.fringeruleassignment.FringeRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.FringeRuleAssignment' ],
	alias : 'viewmodel.rules-fringeruleassignment-viewmodel',
	stores : {
		/* NightPremiumAssignment store declaration */
		fringeRuleAssignmentList : {
			model : 'CapsPay.model.rules.FringeRuleAssignment',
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