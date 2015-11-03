/**
 * This class is the view model for the SystemPrinter detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinterModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-systemprinter-viewmodel',
    requires:['CapsPay.model.system.SystemPrinter'],
	stores:{
		systemSystemPrinter:{
			 model:'CapsPay.model.system.SystemPrinter',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'systemPrinterController/getSystemPrinterList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		// for office combo list
		officeList : {
			model : 'CapsPay.model.setup.Office',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'officeController/getOfficeComboList',
				extraParams:{
					isVirtualOffice : 0
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
	}
   
});