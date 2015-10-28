/**
 * Client - Client Billing Contact detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientbillingcontact.ClientBillingContactModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientbillingcontact-viewmodel',
					requires : [ 'CapsPay.model.client.ClientBillingContact' ],
					stores : {
						clientBillingContactList : {
							model : 'CapsPay.model.client.ClientBillingContact',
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
						contactTypeList : {
							fields : [ {
								name : 'id'
							}, {
								name : 'type'
							} ],
							data : [ {
								id : 'Main',
								type : 'Main'
							}, {
								id : 'Additional',
								type : 'Additional'
							} ]
						}
					}

				});