/**
 * This class is the view model for the AccruedFringes view of client section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.accruedfringes.AccruedFringesModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.client-accruedfringes-viewmodel',
    requires:['CapsPay.model.client.AccruedFringes'],
	stores:{
		accruedFringesList:{
			 model:'CapsPay.model.client.AccruedFringes',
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