/**
 * Client - Client Prod Job Number detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumber',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientprodjobnumber',
					title : 'Client Prod Job Number',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberModel',
							'CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberController',
							'CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberForm' ],
					controller : 'client-clientprodjobnumber-viewctrl',
					viewModel : {
						type : 'client-clientprodjobnumber-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientProdJobNumberGrid',
					formReference : 'clientProdJobNumberForm',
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
						modelName : 'CapsPay.model.client.ClientProdJobNumber',
						reference : 'clientProdJobNumberGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'ClientProductionJobNumberId',
							minWidth : 150,
							hidden : true,
							dataIndex : 'clientProductionJobNumberId'
						}, 
						 {
							text : 'Prod Job Num',
							minWidth : 300,
							dataIndex : 'productionJobNumber'
						},
						{
							text : 'Description',
							minWidth : 300,
							flex : 1,
							dataIndex : 'productionJobNumberDescription'
						}, {
							text : 'Deleted',
							minWidth : 100,
							hidden : true,
							dataIndex : 'deleted'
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
						}
						, {
							text : 'UpdateUser',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateUser'
						}],
						region : 'center',
						bind : {
							store : '{clientProdJobNumberList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'client-clientprodjobnumberform',
						url : 'clientProdJobNumberController/saveOrUpdateclientProdJobNumber',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'ClClientProdJobNum',
						reference : 'clientProdJobNumberForm'
					}

					],
					listeners:{
						afterrender : 'getClientProdJobNummberListByClientId'
					}
				});