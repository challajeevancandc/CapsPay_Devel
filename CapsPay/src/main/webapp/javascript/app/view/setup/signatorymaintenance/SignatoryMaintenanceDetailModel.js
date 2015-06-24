/**
 * This class is the view model for the set up SignatoryMaintenance detail view .
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.setupsignatorymaintenanceviewmodel',
    requires:['CapsPay.model.setup.SignatoryMaintenance'],
	stores:{
		setupSignatoryMaintenance:{
			 model:'CapsPay.model.setup.SignatoryMaintenance',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
		
	}
   
});