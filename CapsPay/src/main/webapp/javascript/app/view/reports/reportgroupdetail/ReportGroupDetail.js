/**
 * Reports - Report Group Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.reports.reportgroupdetail.ReportGroupDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'reports-reportgroupdetail',
					title : 'Report Group',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.reports.reportgroupdetail.ReportGroupDetailModel',
							'CapsPay.view.reports.reportgroupdetail.ReportGroupDetailController',
							'CapsPay.view.reports.reportgroupdetail.ReportGroupDetailForm' ],
					controller : 'reports-reportgroupdetail-viewctrl',
					viewModel : {
						type : 'reports-reportgroupdetail-viewmodel'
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
							xtype : 'combo',
							fieldLabel : 'Report Group',
							valueField : 'id',
							displayField : 'reportGroupCode',
							emptyText : 'Select report group...',
							reference : 'gridReportGroupCmb',
							queryMode : 'local',
							width : '60%',
							labelWidth : 100,
							maxWidth : 400,
							bind : {
								store : '{reportGroupList}'
							},
							listeners : {
								select : 'onReportGroupSelect'
							}

						}, {
							xtype : 'tbseparator'
						} ],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Idreport Group Detail',
							minWidth : 120,
							hidden : true,
							dataIndex : 'id'
						}, {
							text : 'Report Name',
							minWidth : 200,
							flex : 1,
							dataIndex : 'reportName'
						}, {
							text : 'Report Code',
							minWidth : 300,
							flex : 1,
							dataIndex : 'reportCode'
						}, {
							text : 'Is Break On Cost Code',
							minWidth : 200,
							hidden : true,
							dataIndex : 'isBreakOnCostCode'
						}, {
							text : 'Report Order',
							minWidth : 100,
							dataIndex : 'reportOrder'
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
							minWidth : 120,
							dataIndex : 'invoiceCopies'
						}, {
							text : 'Update Count',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateCount'
						}, {
							text : 'Update User',
							minWidth : 100,
							hidden : true,
							dataIndex : 'userName'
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
							store : '{reportListBasedUponReportGroup}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'reports-reportgroupdetailform',
						url : 'reportGroupDetailController/saveOrUpdateReportInReportGroup',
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