/**
 * This class is the view model for the hire trakingkeyset detail view of system section in admin app.
 */

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.trakingkeysetviewmodel',
    requires:['CapsPay.model.system.TrackingKeySet'],
	stores:{
		systemLocations:{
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