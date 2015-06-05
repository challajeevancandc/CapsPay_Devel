/**
 * This class is the view model for the hire location detail view of system section in admin app.
 */

Ext.define('CapsPay.view.system.hireloc.HireLocDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.hirelocationviewmodel',
    requires:['CapsPay.model.HireLocModel'],
	stores:{
		systemHireLocations:{
			 model:'CapsPay.model.HireLocModel',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});