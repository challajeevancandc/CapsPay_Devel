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