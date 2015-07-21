/**
 * system's Other Pay Definition Details
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-otherpaydefdetail',
					title : 'Other Pay Definition',

					requires : [
							'Ext.container.Container',
							'CapsPay.view.system.otherpaydefinition.OtherPayDefDetailModel',
							'CapsPay.view.system.otherpaydefinition.OtherPayDefDetailController',
							'CapsPay.view.system.otherpaydefinition.OtherPayDefForm' ],
					controller : 'system-otherpaydef-viewctrl',
					viewModel : {
						type : 'system-otherpaydef-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'otherPayDefGrid',
					formReference : 'otherPayDefForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						titleText : 'Other Pay Definition',
						reference : 'otherPayDefGrid',
						region : 'center',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Idother Pay Definition',
							dataIndex : 'id',
							minWidth : 200,
							flex : 1,
							hidden : true
						}, {
							text : 'Update Count',
							dataIndex : 'updateCount',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Other Pay Code',
							dataIndex : 'otherPayCode',
							minWidth : 150,
							flex : 1
						}, {
							text : 'Description',
							dataIndex : 'description',
							minWidth : 350,
							flex : 1
						}, {
							text : 'Am Pay Code',
							dataIndex : 'amPayCode',
							minWidth : 120,
							flex : 1
						}, {
							text : 'Scale Rate',
							dataIndex : 'scaleRate',
							minWidth : 120,
							flex : 1
						}, {
							text : 'Affects OT',
							dataIndex : 'affectsOtRate',
							minWidth : 120,
							flex : 1
						}, {
							text : 'x Daily Rate',
							dataIndex : 'payUsingOccScaleRate',
							minWidth : 120,
							flex : 1
						}, {
							text : 'Supplemental Pay',
							dataIndex : 'suplPay',
							minWidth : 150,
							flex : 1,
							hidden : true
						}

						],
						bind : {
							store : '{systemOtherPayDef}'
						},
						flex : 1,
						split : true,
						listeners : {
							itemclick : 'onOtherPayDefSelect'
						}
					}, {
						xtype : 'system-otherpaydefform',
						url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'otherPayDefForm'
					}

					]
				});