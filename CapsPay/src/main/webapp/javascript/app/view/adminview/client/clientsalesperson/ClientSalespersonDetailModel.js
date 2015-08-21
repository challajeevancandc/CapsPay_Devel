/**
 * Client -  Client Salesperson detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonDetailModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientsalespersondetail-viewmodel',
			requires : [ 'CapsPay.model.client.ClientSalesperson' ],
			stores : {
				clientSalespersonList : {
					model : 'CapsPay.model.client.ClientSalesperson',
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
				salespersonList : {
					model : 'CapsPay.model.client.ClientSalesperson',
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