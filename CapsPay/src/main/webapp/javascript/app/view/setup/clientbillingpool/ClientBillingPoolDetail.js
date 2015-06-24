/**
 * Setup- client billing pool detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.clientbillingpool.ClientBillingPoolDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-clientbillingpooldetail',
					title : 'Client Billing Pool',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.setup.clientbillingpool.ClientBillingPoolDetailController',
							'CapsPay.view.setup.clientbillingpool.ClientBillingPoolDetailModel',
							'CapsPay.view.setup.clientbillingpool.ClientBillingPoolForm' ],
					controller : 'setupclientbillingpooldetailctrl',
					viewModel : {
						type : 'setupclientbillingpoolviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridObjXtype : 'customgrid',
					formObjXtype : 'setupclientbillingpoolform',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						region : 'center',
						xtype : 'customgrid',
						titleText : 'Client Billing Pool',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'IdClient Billing Pool',
							flex : 1,
							hidden : true,
							minWidth : 100,
							flex : 1,
							dataIndex : 'idClientBillingPool'
						}, {
							text : 'Update Count',
							minWidth : 130,
							hidden : true,
							flex : 1,
							dataIndex : 'updateCount'
						}, {
							text : 'Pool Name',
							minWidth : 300,
							flex : 1,
							dataIndex : 'poolName'
						}, {
							text : 'Description',
							minWidth : 400,
							flex : 1,
							dataIndex : 'description'
						}, {
							text : 'Is Active',
							minWidth : 100,
							flex : 1,
							dataIndex : 'isActive'
						}, {
							text : 'Id Eor',
							minWidth : 100,
							hidden : true,
							flex : 1,
							dataIndex : 'idEor'
						}, {
							text : 'updateDateTime',
							minWidth : 130,
							hidden : true,
							flex : 1,
							dataIndex : 'updateDateTime'
						}, {
							text : 'Update User',
							minWidth : 130,
							hidden : true,
							flex : 1,
							dataIndex : 'updateUser'
						} ],
						bind : {
							store : '{setupClientBillingPoolList}'
						},
						flex : 1,
						listeners : {
							itemclick : 'onClientBillingPoolSelect'
						}
					}, {
						xtype : 'setupclientbillingpoolform',
						region : 'south',
						url : '',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyBtn : false,
						reference : 'setupclientbillingpoolform'
					}

					]
				});