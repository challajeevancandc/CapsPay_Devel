/**
 * This class is the view model for the ClientEmployees view of client section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployees.ClientEmployeesModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.client-clientemployees-viewmodel',
    requires:['CapsPay.model.client.ClientEmployees'],
	stores:{
		clientEmployeesList:{
			 model:'CapsPay.model.client.ClientEmployees',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});