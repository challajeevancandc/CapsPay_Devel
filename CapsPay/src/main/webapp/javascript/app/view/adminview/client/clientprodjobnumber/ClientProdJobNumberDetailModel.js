/**
 * Client -  Client Prod Job Number detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberDetailModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientprodjobnumberdetail-viewmodel',
			requires : [ 'CapsPay.model.client.ClientProdJobNumber' ],
			stores : {
				clientProdJobNumberList : {
					model : 'CapsPay.model.client.ClientProdJobNumber',
					autoLoad : false,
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