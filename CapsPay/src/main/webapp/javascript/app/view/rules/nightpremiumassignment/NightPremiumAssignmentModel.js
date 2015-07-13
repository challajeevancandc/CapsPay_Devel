/**
 * Admin's rules - Night Premium Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.nightpremiumassignment.NightPremiumAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.NightPremiumAssignment' ],
	alias : 'viewmodel.rules-nightpremiumassignment-viewmodel',
	stores : {
		/* NightPremiumAssignment store declaration */
		nightPremiumAssignmentList : {
			model : 'CapsPay.model.rules.NightPremiumAssignment',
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