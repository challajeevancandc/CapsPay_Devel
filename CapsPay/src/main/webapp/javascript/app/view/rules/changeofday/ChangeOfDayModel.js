/**
 * Admin's rules - Change Of Day viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.changeofday.ChangeOfDayModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ChangeOfDay', 'CapsPay.model.rules.ChangeOfDayDetail' ],
	alias : 'viewmodel.rules-changeofday-viewmodel',
	stores : {
		/* ChangeOfDay store declaration */
		changeOfDayList : {
			model : 'CapsPay.model.rules.ChangeOfDay',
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