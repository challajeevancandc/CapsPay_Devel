/**
 * system's PayTypeMapping details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-paytypemappingdetail',
					title : 'PayType Mapping',

					requires : [
							'Ext.container.Container',
							'CapsPay.view.system.paytypemapping.PayTypeMappingDetailModel',
							'CapsPay.view.system.paytypemapping.PayTypeMappingDetailController',
							'CapsPay.view.system.paytypemapping.PayTypeMappingForm' ],
					controller : 'system-paytypemapping-viewctrl',
					viewModel : {
						type : 'system-paytypemapping-viewmodel'
					},
					// added property to get the grid object and form dynamically
					gridReference : 'payTypeMappingGrid',
					formReference : 'payTypeMappingForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						region : 'center',
						reference  : 'payTypeMappingGrid',
						titleText : 'PayType Mapping',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Idgross Mapping',
							dataIndex : 'idgrossMapping',
							minWidth : 150,
							flex : 1,
							hidden : true
						}, {
							text : 'Idcontract',
							dataIndex : 'idcontract',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Idunioncontract',
							dataIndex : 'idunioncontract',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Idschedule',
							dataIndex : 'idschedule',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Idscheduleoccupation',
							dataIndex : 'idscheduleoccupation',
							minWidth : 150,
							flex : 1,
							hidden : true
						}, {
							text : 'Meal Penalty',
							dataIndex : 'mealPenalty',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Update Count',
							dataIndex : 'updateCount',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Htg Pay Code',
							dataIndex : 'htgPayCode',
							minWidth : 150,
							flex : 1
						}, {
							text : 'Mult',
							dataIndex : 'gMult',
							minWidth : 50,
							flex : 1
						}, {
							text : 'Day Number',
							dataIndex : 'dayNumber',
							minWidth : 120,
							flex : 1
						}, {
							text : 'Work Status',
							dataIndex : 'workStatusDesc',
							minWidth : 120,
							flex : 1
						}, {
							text : 'Pay Type Code',
							dataIndex : 'payTypeCode',
							minWidth : 120,
							flex : 1
						},
						// {text:'Actual
						// Work',dataIndex:'actualWork',width:120},
						{
							text : 'Pensionable',
							dataIndex : 'pensionable',
							minWidth : 120,
							flex : 1,
							hidden : true
						}, {
							text : 'Contract Name',
							dataIndex : 'contractName',
							minWidth : 120,
							flex : 1
						}, {
							text : 'Union Id',
							dataIndex : 'unionId',
							minWidth : 100,
							flex : 1
						}, {
							text : 'Schedule',
							dataIndex : 'scheduleName',
							minWidth : 100,
							flex : 1
						}, {
							text : 'Occ Code',
							dataIndex : 'occCode',
							minWidth : 100,
							flex : 1
						}, {
							text : 'Compable',
							dataIndex : 'compable',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Taxable',
							dataIndex : 'taxable',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Billable',
							dataIndex : 'billable',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Holidayable',
							dataIndex : 'holidayable',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Vacationable',
							dataIndex : 'vacationable',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'Incl Gold Hrs In Weekly Gty',
							dataIndex : 'inclGoldHrsInWeeklyGty',
							minWidth : 200,
							flex : 1
						}, {
							text : 'Sort Order',
							dataIndex : 'sortOrder',
							minWidth : 100,
							flex : 1
						} ],
						bind : {
							store : '{systemPayTypeMapping}'
						},
						flex : 1,
						split : true,
						listeners : {
							itemclick : 'onPayTypeMappingSelect'
						}
					}, {
						xtype : 'system-paytypemappingform',
						url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'payTypeMappingForm'
					}

					]
				});