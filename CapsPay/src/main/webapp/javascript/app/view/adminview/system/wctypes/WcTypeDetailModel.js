/**
 * This class is the view model for the W/c Type detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wctypes.WcTypeDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-wctype-viewmodel',
    requires:['CapsPay.model.system.WcType'],
	stores:{
		systemWcTypeList:{
			 model:'CapsPay.model.system.WcType',
//			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'wcTypeController/getAllWcTypeList',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});