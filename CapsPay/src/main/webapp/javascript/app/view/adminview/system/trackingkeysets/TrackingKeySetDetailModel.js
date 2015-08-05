/**
 * This class is the view model for the trackingkeyset detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.trackingkeysets.TrackingKeySetDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-trackingkeyset-viewmodel',
    requires:['CapsPay.model.system.TrackingKeySet'],
	stores:{
		systemTrackingKeySet:{
			 model:'CapsPay.model.system.TrackingKeySet',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'trackingKeySetController/getTrackingKeySetList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});