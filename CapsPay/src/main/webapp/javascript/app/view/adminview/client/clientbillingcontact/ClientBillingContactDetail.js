/**
 * Client - Client Billing Contact detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientbillingcontactdetail',
					title : 'Client Billing Contact',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailModel',
							'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailController',
							'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactForm' ],
					controller : 'client-clientbillingcontactdetail-viewctrl',
					viewModel : {
						type : 'client-clientbillingcontactdetail-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientBillingContactGrid',
					formReference : 'clientBillingContactForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						// this model name property is used to add column level filter based
						// upon model data type
						modelName : 'CapsPay.model.client.ClientBillingContact',
						reference : 'clientBillingContactGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Id Client Billing Contact',
							minWidth : 120,
							hidden : true,
							dataIndex : 'id'
						}, {
							text : 'Type',
							minWidth : 100,
							dataIndex : 'type'
						}, {
							text : 'IdClient',
							minWidth : 100,
							hidden : true,
							dataIndex : 'idClient'
						}, {
							text : 'Client Name',
							minWidth : 300,
							hidden : true,
							dataIndex : 'clientName'
						}, {
							text : 'AM Customer Num',
							minWidth : 200,
							hidden : true,
							dataIndex : 'amCustomerNum'
						}, {
							text : 'Contact Dear',
							minWidth : 200,
							hidden : true,
							dataIndex : 'contactDear'
						}, {
							text : 'Contact First',
							minWidth : 200,
							flex : 1,
							dataIndex : 'contactFirst'
						}, {
							text : 'Contact Last',
							minWidth : 200,
							flex : 1,
							dataIndex : 'contactLast'
						}, {
							text : 'Contact Title',
							minWidth : 200,
							dataIndex : 'contactTitle'
						}, {
							text : 'Address 1',
							minWidth : 150,
							dataIndex : 'address1'
						}, {
							text : 'Address 2',
							minWidth : 150,
							hidden : true,
							dataIndex : 'address2'
						}, {
							text : 'Addr Type',
							minWidth : 150,
							hidden : true,
							dataIndex : 'addressType'
						}, {
							text : 'City',
							minWidth : 100,
							dataIndex : 'city'
						}, {
							text : 'State',
							minWidth : 100,
							dataIndex : 'state'
						}, {
							text : 'Zip',
							minWidth : 100,
							dataIndex : 'zip'
						}, {
							text : 'Country',
							minWidth : 100,
							hidden : true,
							dataIndex : 'country'
						}, {
							text : 'Phone 1',
							minWidth : 100,
							hidden : true,
							dataIndex : 'phone1'
						}, {
							text : 'Phone 2',
							minWidth : 100,
							hidden : true,
							dataIndex : 'phone2'
						}, {
							text : 'Fax',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'fax'
						}, {
							text : 'Email',
							minWidth : 130,
							hidden : true,
							dataIndex : 'email'
						}, {
							text : 'Update Count',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'updateCount'
						}, {
							text : 'UpdateDatetime',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'updateDatetime'
						}, {
							text : 'Update User',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'updateUser'
						} ],
						region : 'center',
						bind : {
							store : '{clientBillingContactList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'client-clientbillingcontactform',
						url : '',
						region : 'south',
						flex : 2,
						maxHeight : 510,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'clientBillingContactForm'
					}

					]
				});