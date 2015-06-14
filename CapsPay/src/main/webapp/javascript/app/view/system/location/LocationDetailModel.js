/**
 * This class is the view model for the hire location detail view of system section in admin app.
 * @author kshahu
 */

Ext.define('CapsPay.view.system.location.LocationDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.locationviewmodel',
    requires:['CapsPay.model.system.Location'],
	stores:{
		systemLocations:{
			 model:'CapsPay.model.system.Location',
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