/**
 * This class is the view model for the system's lookup table detail view of the application.
 */
Ext.define('CapsPay.view.adminview.system.lookuptable.LookUpTableModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.system-lookuptable-viewmodel',
	requires : [ 'CapsPay.model.system.LookUpTable' ],
	stores : {
		systemLookUpTable : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getAllLookupValues',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		}
	}

});