/**
 * Client - Client Salesperson detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientsalesperson.ClientSalesperson',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientsalesperson',
					title : 'Client Salesperson',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonModel',
							'CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonController',
							'CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonForm' ],
					controller : 'client-clientsalesperson-viewctrl',
					viewModel : {
						type : 'client-clientsalesperson-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientSalespersonGrid',
					formReference : 'clientSalespersonForm',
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
						modelName : 'CapsPay.model.client.ClientSalesperson',
						reference : 'clientSalespersonGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'SalespersonId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'salespersonId'
						}, {
							text : 'Client Salesperson Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientSalespersonId'
						}, {
							text : 'Salesperson Code',
							minWidth : 200,
							dataIndex : 'salespersonCode'
						}, {
							text : 'Salesperson Name',
							minWidth : 100,
							flex : 1,
							dataIndex : 'salespersonName'
						}, {
							text : 'Rate Year 1',
							minWidth : 120,
							dataIndex : 'rateYear1',
							renderer:  Ext.util.Format.numberRenderer('0.00')
						}, {
							text : 'Rate Year 2',
							minWidth : 120,
							dataIndex : 'rateYear2',
							renderer:  Ext.util.Format.numberRenderer('0.00')
						}, {
							text : 'Rate Year 3',
							minWidth : 120,
							dataIndex : 'rateYear3',
							renderer:  Ext.util.Format.numberRenderer('0.00')
						}, {
							text : 'Effective Date',
							minWidth : 120,
							dataIndex : 'effectiveDate'
						}, {
							text : 'Update Count',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateCount'
						}, {
							text : 'UpdateDatetime',
							minWidth : 200,
							hidden : true,
							dataIndex : 'updateDatetime'
						}, {
							text : 'UpdateUser',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateUser'
						} ],
						region : 'center',
						bind : {
							store : '{clientSalespersonList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'client-clientsalespersonform',
						url : 'clientSalespersonController/saveOrUpdateClientSalesperson',
						region : 'south',
						flex : 1,
						maxHeight : 250,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'AxSalesperson',
						reference : 'clientSalespersonForm'
					}

					],
					listeners:{
						afterrender : 'populateClientSalespersonListBasedUponClient'
					}
				});