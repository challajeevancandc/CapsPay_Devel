/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.common.signatory.SignatorySearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.SignatoryMaintenance' ],
	alias : 'viewmodel.common-signatory-signatorysearch-viewmodel',
	stores : {
		/* vendor store declaration */
		signatorySearchList : {
			model : 'CapsPay.model.setup.SignatoryMaintenance',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'signatoryMaintenanceController/getSignatoryMaintenanceList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});