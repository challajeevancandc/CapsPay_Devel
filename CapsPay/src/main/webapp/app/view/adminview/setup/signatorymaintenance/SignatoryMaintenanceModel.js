/**
 * This class is the view model for the set up SignatoryMaintenance detail view .
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.setup-signatorymaintenance-viewmodel',
    requires:['CapsPay.model.setup.SignatoryMaintenance'],
	stores:{
		setupSignatoryMaintenanceList : {
			 model:'CapsPay.model.setup.SignatoryMaintenance',
			 autoLoad: false,
			 //remoteSort:true,
			// remoteFilter:true,
			 proxy: {
		            type: 'ajax',
		            url:'signatoryMaintenanceController/getSignatoryMaintenanceList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
		
	}
   
});