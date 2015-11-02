/**
 * Client - Client Coordinator detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcoordinators.ClientCoordinator',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientcoordinator',
					title : 'Client Coordinators',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorModel',
							'CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorController',
							'CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorForm' ],
					controller : 'client-clientcoordinator-viewctrl',
					viewModel : {
						type : 'client-clientcoordinator-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientCoordinatorGrid',
					formReference : 'clientCoordinatorForm',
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
						modelName : 'CapsPay.model.client.ClientCoordinator',
						reference : 'clientCoordinatorGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Client Coordinator Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientCoordinatorId'
						}, {
							text : 'Coordinator Name',
							minWidth : 300,
							flex : 1,
							dataIndex : 'clientCoordinatorName'
						}, {
							text : 'User ID',
							minWidth : 100,
							hidden : true,
							dataIndex : 'securityUserId'
						}, {
							text : 'Client ID',
							minWidth : 100,
							hidden : true,
							dataIndex : 'clientId'
						}, {
							text : 'Client Name',
							minWidth : 200,
							flex : 1,
//							hidden : true,
							dataIndex : 'clientName'
						} ],
						region : 'center',
						bind : {
							store : '{clientCoordinatorList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'client-clientcoordinatorform',
						url : 'clientCoordinatorController/saveOrUpdateClientCoordinator',
						region : 'south',
						flex : 1,
						maxHeight : 120,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'ClClientCoOrdinator',
						reference : 'clientCoordinatorForm'
					}

					],
					listeners:{
						afterrender : 'populateClientCoordinatorListBasedUponClient'
					}
				});