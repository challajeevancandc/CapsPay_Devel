/**
 * This class is the view model for the set up office detail view .
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.offices.OfficeDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.setupofficeviewmodel',
    requires:['CapsPay.model.setup.Office','CapsPay.model.common.Country','CapsPay.model.common.State'],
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
		},
		countryList:{
			 model:'CapsPay.model.common.Country',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'commonController/getCountryList',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		stateList:{
			 model:'CapsPay.model.common.State',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'commonController/getStateList',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
	}
   
});