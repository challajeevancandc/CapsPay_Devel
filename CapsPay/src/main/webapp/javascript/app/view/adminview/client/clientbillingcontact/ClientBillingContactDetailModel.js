/**
 * Client - Client Billing Contact detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientbillingcontactdetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientBillingContact' ],
					stores : {
						clientBillingContactList : {
							model : 'CapsPay.model.client.ClientBillingContact',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientBillingContactController/getClientBillingContactList',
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