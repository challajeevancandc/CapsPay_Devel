/**
 * Client - Client Fringe Mapping detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientfringemappingdetail',
					title : 'Client Fringe Mapping',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailModel',
							'CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailController',
							'CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingForm' ],
					controller : 'client-clientfringemappingdetail-viewctrl',
					viewModel : {
						type : 'client-clientfringemappingdetail-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientFringeMappingGrid',
					formReference : 'clientFringeMappingForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								// this model name property is used to add column level filter based
								// upon model data type
								modelName : 'CapsPay.model.client.ClientFringeMapping',
								reference : 'clientFringeMappingGrid',
								tbar : [
										{
											xtype : 'combo',
											selectOnFocus : true, 
											forceSelection : true,
											fieldLabel : 'Fringe Rule',
											cls : 'tbLblCls',
											labelSeparator : '',
											valueField : 'fringeRuleId',
											displayField : 'fringeDescription',
											emptyText : 'Select Fringe...',
											reference : 'fringeRuleCombo',
											queryMode : 'local',
											name : 'fringeRuleId',
											width : '50%',
											maxWidth : 450,
											listConfig : {
												minWidth : 300
											},
											bind : {
												store : '{fringeRuleList}'
											},
											listeners : {
												select : 'onFringeRuleSelect'
											}
										}],
								columns : [ {
									xtype : 'rownumberer'
								}, {
									text : 'Fringe Mapping Id',
									minWidth : 120,
									hidden : true,
									dataIndex : 'clientFringeMappingId'
								}, {
									text : 'Client Id',
									minWidth : 100,
									hidden : true,
									dataIndex : 'clientId'
								}, {
									text : 'Fringe Rule Id',
									minWidth : 100,
									hidden : true,
									dataIndex : 'fringeRuleId'
								}, {
									text : 'Fringe Line Id',
									minWidth : 100,
									hidden : true,
									dataIndex : 'fringeTypeId'
								}, {
									text : 'Fringe Line',
									minWidth : 120,
									dataIndex : 'fringeType'
								}, {
									text : 'Day Keys',
									minWidth : 150,
									dataIndex : 'dayKeys'
								}, {
									text : 'Map Type',
									minWidth : 150,
									dataIndex : 'mapType'
								}, {
									text : 'Tk1 Val',
									minWidth : 100,
									reference : 'tk1ValColumn',
									dataIndex : 'tk1Val'
								}, {
									text : 'Tk2 Val',
									minWidth : 100,
									reference : 'tk2ValColumn',
									dataIndex : 'tk2Val'
								}, {
									text : 'Tk3 Val',
									minWidth : 100,
									reference : 'tk3ValColumn',
									dataIndex : 'tk3Val'
								}, {
									text : 'Tk4 Val',
									minWidth : 100,
									reference : 'tk4ValColumn',
									dataIndex : 'tk4Val'
								}, {
									text : 'Tk5 Val',
									minWidth : 100,
									reference : 'tk5ValColumn',
									dataIndex : 'tk5Val'
								}, {
									text : 'tk1From',
									minWidth : 100,
									flex : 1,
									reference : 'tk1FromColumn',
									dataIndex : 'tk1From'
								}, {
									text : 'TK 2 From',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk2FromColumn',
									dataIndex : 'tk2From'
								}, {
									text : 'TK 3 From',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk3FromColumn',
									dataIndex : 'tk3From'
								}, {
									text : 'TK 4 From',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk4FromColumn',
									dataIndex : 'tk4From'
								}, {
									text : 'TK 5 From',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk5FromColumn',
									dataIndex : 'tk5From'
								}, {
									text : 'tk1To',
									minWidth : 100,
									flex : 1,
									reference : 'tk1ToColumn',
									dataIndex : 'tk1To'
								}, {
									text : 'TK 2 To',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk2ToColumn',
									dataIndex : 'tk2To'
								}, {
									text : 'TK 3 To',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk3ToColumn',
									dataIndex : 'tk3To'
								}, {
									text : 'TK 4 To',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk4ToColumn',
									dataIndex : 'tk4To'
								}, {
									text : 'TK 5 To',
									minWidth : 100,
									hidden : true,
									flex : 1,
									reference : 'tk5ToColumn',
									dataIndex : 'tk5To'
								}, {
									text : 'TK 6 Val',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk6ValColumn',
									dataIndex : 'tk6Val'
								}, {
									text : 'TK 6 From',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk6FromColumn',
									dataIndex : 'tk6From'
								}, {
									text : 'TK 6 To',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk6ToColumn',
									dataIndex : 'tk6To'
								}, {
									text : 'TK 7 Val',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk7ValColumn',
									dataIndex : 'tk7Val'
								}, {
									text : 'TK 7 From',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk7FromColumn',
									dataIndex : 'tk7From'
								}, {
									text : 'TK 7 To',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk7ToColumn',
									dataIndex : 'tk7To'
								}, {
									text : 'TK 8 Val',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk8ValColumn',
									dataIndex : 'tk8Val'
								}, {
									text : 'TK 8 From',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk8FromColumn',
									dataIndex : 'tk8From'
								}, {
									text : 'TK 8 To',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk8ToColumn',
									dataIndex : 'tk8To'
								}, {
									text : 'TK 9 Val',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk9ValColumn',
									dataIndex : 'tk9Val'
								}, {
									text : 'TK 9 From',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk9FromColumn',
									dataIndex : 'tk9From'
								}, {
									text : 'TK 9 To',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk9ToColumn',
									dataIndex : 'tk9To'
								}, {
									text : 'TK 10 Val',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk10ValColumn',
									dataIndex : 'tk10Val'
								}, {
									text : 'TK 10 From',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk10FromColumn',
									dataIndex : 'tk10From'
								}, {
									text : 'TK 10 To',
									minWidth : 100,
									flex : 1,
									hidden : true,
									reference : 'tk10ToColumn',
									dataIndex : 'tk10To'
								}, {
									text : 'UpdateCount',
									minWidth : 100,
									hidden : true,
									dataIndex : 'updateCount'
								} ],
								region : 'center',
								bind : {
									store : '{clientFringeMappingList}'
								},
								flex : 1,
								split : true
							}, {
								xtype : 'client-clientfringemappingform',
								url : 'clientFringeMappingController/saveOrUpdateClientFringeMapping',
								region : 'south',
								flex : 2,
								maxHeight : 340,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								permissionType : 'FrFringeMapping',
								reference : 'clientFringeMappingForm'
							}

					],
					listeners:{
						afterrender : 'setTrackingKeys'
					}
				});