/**
 * This class is the view model for the W/c Type detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.wctypes.WcTypeDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.wctypeviewmodel',
    requires:['CapsPay.model.system.WcType'],
	stores:{
		systemLocations:{
			 model:'CapsPay.model.system.WcType',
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