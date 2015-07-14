/**
 * Admin's rules - Prod Fee Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.prodfeeassignment.ProdFeeAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ProdFeeAssignment' ],
	alias : 'viewmodel.rules-prodfeeassignment-viewmodel',
	stores : {
		/* ProdFeeAssignment store declaration */
		prodFeeAssignmentList : {
			model : 'CapsPay.model.rules.ProdFeeAssignment',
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