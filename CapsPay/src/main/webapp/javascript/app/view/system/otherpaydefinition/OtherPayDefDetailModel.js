/**
 * This class is the view model for the OtherPayDefinition detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-otherpaydef-viewmodel',
    requires:['CapsPay.model.system.OtherPayDef'],
	stores:{
		systemOtherPayDef:{
			 model:'CapsPay.model.system.OtherPayDef',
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