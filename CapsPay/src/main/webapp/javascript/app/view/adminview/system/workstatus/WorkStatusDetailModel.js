/**
 * This class is the view model for the W/c Mapping detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-workstatus-viewmodel',
    requires:['CapsPay.model.system.WorkStatus'],
	stores:{
		systemWorkStatus:{
			 model:'CapsPay.model.system.WorkStatus',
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