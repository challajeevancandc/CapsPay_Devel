/**
 * This class is the view model for the system's State Min Wage detail view of the application.
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-stateminimumwage-viewmodel',
    requires:['CapsPay.model.system.StateMinimumWage'],
	stores:{
		systemStateMinimumWage:{
			 model:'CapsPay.model.system.StateMinimumWage',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'stateMinimumWageController/getStateMinimumWageList',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});