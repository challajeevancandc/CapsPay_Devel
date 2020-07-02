/**
 * Client - Client Coordinator detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientcoordinator-viewmodel',
	requires : ['CapsPay.model.client.ClientCoordinator', 'CapsPay.model.security.User'],
	stores : {
		clientCoordinatorList : {
			model : 'CapsPay.model.client.ClientCoordinator',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientCoordinatorController/getClientCoordinatorList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientCoordinatorComboList : {
			model : 'CapsPay.model.security.User',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientCoordinatorController/getClientCoordinatorComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		coordinatorTypeList : {
			fields : ['coordinatorType', 'coordinatorTypeDescription'],
			data : [{
				"coordinatorType" : "A",
				"coordinatorTypeDescription" : "Additional"
			}, {
				"coordinatorType" : "M",
				"coordinatorTypeDescription" : "Main"
			}]
		}
	}
});