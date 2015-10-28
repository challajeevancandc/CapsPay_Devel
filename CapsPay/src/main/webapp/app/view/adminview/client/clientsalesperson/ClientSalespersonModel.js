/**
 * Client -  Client Salesperson detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientsalesperson-viewmodel',
			requires : [ 'CapsPay.model.client.ClientSalesperson' ],
			stores : {
				clientSalespersonList : {
					model : 'CapsPay.model.client.ClientSalesperson',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'clientSalespersonController/getClientSalespersonList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				salespersonComboList : {
					model : 'CapsPay.model.client.ClientSalesperson',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'salespersonController/getSalespersonComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});