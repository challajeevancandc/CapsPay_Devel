/**
 * This class is the view model for the system's State Min Wage detail view of the application.
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.system.stateminwages.StateMinWageDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-stateminwage-viewmodel',
    requires:['CapsPay.model.system.StateMinWage'],
	stores:{
		systemStateMinWages:{
			 model:'CapsPay.model.system.StateMinWage',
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