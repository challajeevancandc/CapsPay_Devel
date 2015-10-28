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
						
						// for contact Type List
						contactTypeList : {
							fields : [ 'addressType', 'addressTypeDescription' ],
							data : [ {
								"addressType" : "C",
								"addressTypeDescription" : "Additional"
							}, {
								"addressType" : "P",
								"addressTypeDescription" : "Main"
							}
							// ...
							]
						}
					}

				});