/**
 * This class is the view model for the ExpDefinition detail adminview of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expdefinitions.ExpDefinitionDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-expdefinition-viewmodel',
    requires:['CapsPay.model.system.ExpDefinition'],
	stores:{
		systemExpDefinition:{
			 model:'CapsPay.model.system.ExpDefinition',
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