/**
 * This class is the view model for the set up salesperson detail view .
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.salesperson.SalespersonDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.setup-salesperson-viewmodel',
    requires:['CapsPay.model.setup.Salesperson'],
	stores:{
		setupSalesperson:{
			 model:'CapsPay.model.setup.Salesperson',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'salespersonController/getSalespersonList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
		
	}
   
});