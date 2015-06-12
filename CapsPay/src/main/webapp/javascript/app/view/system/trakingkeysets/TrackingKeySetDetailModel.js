/**
 * This class is the view model for the trakingkeyset detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.trakingkeysetviewmodel',
    requires:['CapsPay.model.system.TrackingKeySet'],
	stores:{
		systemTrakingKeySet:{
			 model:'CapsPay.model.system.TrackingKeySet',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});