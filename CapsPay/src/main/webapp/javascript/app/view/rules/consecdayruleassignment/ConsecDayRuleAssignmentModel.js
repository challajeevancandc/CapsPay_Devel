/**
 * Admin's rules - Consec Day Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.consecdayruleassignment.ConsecDayRuleAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ConsecDayRuleAssignment' ],
	alias : 'viewmodel.rules-consecdayruleassignment-viewmodel',
	stores : {
		/* ConsecDayRuleAssignment store declaration */
		consecDayRuleAssignmentList : {
			model : 'CapsPay.model.rules.ConsecDayRuleAssignment',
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