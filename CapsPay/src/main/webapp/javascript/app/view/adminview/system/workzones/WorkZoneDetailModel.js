/**
 * This class is the view model for the Work Zone detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-workzone-viewmodel',
    requires:['CapsPay.model.system.WorkZone'],
	stores:{
		systemWorkZone:{
			 model:'CapsPay.model.system.WorkZone',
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