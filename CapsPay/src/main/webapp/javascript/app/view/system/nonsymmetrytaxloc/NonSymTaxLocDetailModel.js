/**
 * This class is the view model for the NonSymTaxLocation detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.nonsymtaxlocviewmodel',
    requires:['CapsPay.model.system.NonSymTaxLoc'],
	stores:{
		systemHireLocations:{
			 model:'CapsPay.model.system.NonSymTaxLoc',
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