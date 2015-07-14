/**
 * Admin's rules - Change Of Day Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.changeofdayassignment.ChangeOfDayAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ChangeOfDayAssignment' ],
	alias : 'viewmodel.rules-changeofdayassignment-viewmodel',
	stores : {
		/* ChangeOfDayAssignment store declaration */
		changeOfDayAssignmentList : {
			model : 'CapsPay.model.rules.ChangeOfDayAssignment',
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