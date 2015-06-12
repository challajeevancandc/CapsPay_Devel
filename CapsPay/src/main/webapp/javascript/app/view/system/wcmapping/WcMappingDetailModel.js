/**
 * This class is the view model for the W/c Mapping detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.wcmappingviewmodel',
    requires:['CapsPay.model.system.WcMapping'],
	stores:{
		systemWcMapping:{
			 model:'CapsPay.model.system.WcMapping',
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