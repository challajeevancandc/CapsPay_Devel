/**
 * Client -  Client Prod Job Number detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientprodjobnumber-viewmodel',
			requires : [ 'CapsPay.model.client.ClientProdJobNumber' ],
			stores : {
				clientProdJobNumberList : {
					model : 'CapsPay.model.client.ClientProdJobNumber',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'clientProdJobNumberController/getClientProdJobNumberList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});