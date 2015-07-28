/**
 * Project - Report Group Detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.project.reportgroupdetail.ReportGroupDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'project-reportgroupdetail',
					title : 'Report Group Detail',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.project.reportgroupdetail.ReportGroupDetailModel',
							'CapsPay.view.project.reportgroupdetail.ReportGroupDetailController',
							'CapsPay.view.project.reportgroupdetail.ReportGroupDetailForm' ],
					controller : 'project-reportgroupdetail-viewctrl',
					viewModel : {
						type : 'project-reportgroupdetail-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'reportGroupDetailGrid',
					formReference : 'reportGroupDetailForm',
					// End

					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						region : 'center',
						reference : 'reportGroupDetailGrid',
						tbar : [ {
							xtype : 'displayfield',
							fieldLabel : 'Report Group',
							name:''
						}, {
							xtype : 'tbseparator'
						} ],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Idreport Group Detail Project',
							minWidth : 120,
							hidden : true,
							dataIndex : 'id'
						}, {
							text : 'Update Count',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateCount'
						}, {
							text : 'Idreport',
							minWidth : 120,
							hidden : true,
							dataIndex : 'idreport'
						}, {
							text : 'Report Name',
							minWidth : 200,
							flex : 1,
							dataIndex : 'reportName'
						}, {
							text : 'Batch Copies',
							minWidth : 100,
							dataIndex : 'batchCopies'
						}, {
							text : 'Edit Copies',
							minWidth : 100,
							dataIndex : 'editCopies'
						}, {
							text : 'Invoice Copies',
							minWidth : 100,
							dataIndex : 'invoiceCopies'
						},{
							text : 'Break Cost Code',
							minWidth : 120,
							dataIndex : 'isBreakCostCode'
						}, {
							text : 'Report Order',
							minWidth : 100,
							dataIndex : 'reportOrder'
						},  {
							text : 'Update User',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateUser'
						}, {
							text : 'Update DateTime',
							minWidth : 150,
							hidden : true,
							dataIndex : 'updateDatetime',
							flex : 1
						}

						],
						region : 'center',
						bind : {
							store : '{reportGroupDetailList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'project-reportgroupdetailform',
						url : '',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'reportGroupDetailForm'
					}

					]

				});