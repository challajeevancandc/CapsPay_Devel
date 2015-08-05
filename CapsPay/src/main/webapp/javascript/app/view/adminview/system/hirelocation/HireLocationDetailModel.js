/**
 * This class is the view model for the hire location detail view of system section in admin app.
 */

Ext.define('CapsPay.view.adminview.system.hirelocation.HireLocationDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-hirelocation-viewmodel',
    requires:['CapsPay.model.system.HireLocation'],
	stores:{
		systemHireLocations:{
			 model:'CapsPay.model.system.HireLocation',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'hireLocationController/getHireLocationsList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});