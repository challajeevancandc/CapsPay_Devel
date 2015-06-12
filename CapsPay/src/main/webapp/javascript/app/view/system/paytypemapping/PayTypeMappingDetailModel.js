/**
 * This class is the view model for the PayTypeMapping detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.paytypemappingviewmodel',
    requires:['CapsPay.model.system.PayTypeMapping'],
	stores:{
		systemPayTypeMapping:{
			 model:'CapsPay.model.system.PayTypeMapping',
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