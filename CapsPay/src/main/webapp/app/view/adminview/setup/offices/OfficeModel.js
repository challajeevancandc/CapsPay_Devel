/**
 * This class is the view model for the set up office detail view .
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.setup-office-viewmodel',
    requires:['CapsPay.model.setup.Office'],
	stores:{
		setupOfficesList:{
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
		// For Country combo list
		countryList : {
			model : 'CapsPay.model.common.Country',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getCountryList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for State combo list
		stateList : {
			model : 'CapsPay.model.common.State',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getStateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		
	}
   
});