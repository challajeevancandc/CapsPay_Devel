/**
 * Client - Client Coordinator detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorDetailModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientcoordinatordetail-viewmodel',
			requires : [ 'CapsPay.model.client.ClientCoordinator' ],
			stores : {
				clientCoordinatorList : {
					model : 'CapsPay.model.client.ClientCoordinator',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : '',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				coordinatorList : {
					model : 'CapsPay.model.client.ClientCoordinator',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : '',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});