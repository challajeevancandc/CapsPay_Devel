/**
 * This class is the view model for the set up office detail view .
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.setup-office-viewmodel',
    requires:['CapsPay.model.setup.Office'],
	stores:{
		setupOffices:{
			 model:'CapsPay.model.setup.Office',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'officeController/getOfficesList',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
		
	}
   
});