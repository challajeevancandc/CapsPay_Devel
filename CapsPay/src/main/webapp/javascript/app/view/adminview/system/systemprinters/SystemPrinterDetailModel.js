/**
 * This class is the view model for the SystemPrinter detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinterDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-systemprinter-viewmodel',
    requires:['CapsPay.model.system.SystemPrinter'],
	stores:{
		systemSystemPrinter:{
			 model:'CapsPay.model.system.SystemPrinter',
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