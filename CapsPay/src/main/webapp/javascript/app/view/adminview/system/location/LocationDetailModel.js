/**
 * This class is the view model for the hire location detail view of system section in admin app.
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.location.LocationDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-location-viewmodel',
    requires:['CapsPay.model.system.Location'],
	stores:{
		systemLocations:{
			 model:'CapsPay.model.system.Location',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'locationController/getAllLocationValues',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});