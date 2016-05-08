/**
 * Main -> EOR - Agent Maintenance detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenance',
				{
					extend : 'Ext.container.Container',
					xtype : 'main-eor-agentmaintenance',
					title : 'Agent Maintenance',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceModel',
							'CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceController',
							'CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceForm' ],
					controller : 'main-eor-agentmaintenance-viewctrl',
					viewModel : {
						type : 'main-eor-agentmaintenance-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'agentMaintenanceGrid',
					formReference : 'agentMaintenanceForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						enableGridFilter : true,
						modelName :'CapsPay.model.eor.AgentMaintenance',
						// for paging
						enablePaging : {
							storeName : '{agentList}'
						},
						reference : 'agentMaintenanceGrid',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Agent Id',
							dataIndex : 'agentId',
							minWidth : 80,
							hidden : true
						}, {
							text : 'Active',
							dataIndex : 'isActive',
							minWidth : 80,
							hidden : true
						}, {
							text : 'Create Datetime',
							dataIndex : 'createDatetime',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Update Datetime',
							dataIndex : 'updateDatetime',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Update User',
							dataIndex : 'userId',
							minWidth : 100,
							hidden : true
						}, {
							text : 'UpdateCount',
							dataIndex : 'updateCount',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Agent Number',
							minWidth : 100,
							dataIndex : 'agentNumber',
							filterField : true
						}, {
							text : 'Agent Name',
							minWidth : 180,
							dataIndex : 'agentName',
							flex : 1,
							filterField : true
						}, {
							text : 'Address 1',
							minWidth : 180,
							dataIndex : 'address1',
							flex : 1,
							filterField : true
						}, {
							text : 'City',
							dataIndex : 'city',
							minWidth : 150,
							filterField : true
						}, {
							text : 'State',
							dataIndex : 'state',
							minWidth : 100,
							filterField : true
						}, {
							text : 'Country',
							minWidth : 150,
							dataIndex : 'country',
							filterField : true
						}, {
							text : 'Zip',
							minWidth : 100,
							dataIndex : 'zip',
							filterField : true
						}, {
							text : 'Email',
							minWidth : 150,
							hidden : true,
							dataIndex : 'email'
						}, {
							text : 'Phone 1',
							dataIndex : 'phone1',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Phone 2',
							dataIndex : 'phone2',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Fax',
							dataIndex : 'fax',
							minWidth : 100,
							hidden : true
						}

						],
						region : 'center',
						bind : {
							store : '{agentList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'mainview.eor.agentmaintenanceform',
						url : 'agentMaintenanceController/saveOrUpdateAgentMaintenance',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isNotesBtn : true ,
						permissionType : 'AxAgent',
						reference : 'agentMaintenanceForm'
					}

					],
					listeners : {
						afterrender : 'afterViewRender'
					}
				});