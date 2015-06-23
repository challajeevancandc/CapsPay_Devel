/**
 * This class is the view model for the NonSymTaxLocation detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytax.NonSymTaxDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.nonsymtaxviewmodel',
    requires:['CapsPay.model.system.NonSymTax'],
	stores:{
		systemNonSymTax:{
			 model:'CapsPay.model.system.NonSymTax',
			 autoLoad: true,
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