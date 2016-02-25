/**
 * Main's inquiry - DuplicatePayments view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePayments',
				{
					extend : 'Ext.container.Container',
					// extend : 'Ext.form.Panel',
					xtype : 'inquiry-duplicatepayments',
					title : 'Monthly Wage Count',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsModel',
							'CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsController',
							'CapsPay.view.common.CustomForm' ],
					controller : 'inquiry-duplicatepayments-viewctrl',
					viewModel : {
						type : 'inquiry-duplicatepayments-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'duplicatePaymentsGrid',
					formReference : 'duplicatePaymentsForm',
					// End
					layout : {
						type : 'border'
					},
					items : [ {
						xtype : 'form',
						region : 'north',
						reference : 'duplicatePaymentsForm',
						layout : {
							type : 'vbox',
							align : 'stretch'
						},
						bodyPadding : 10,
						fieldDefaults : {
							labelSeparator : ''
						},
						items : [ {
							xtype : 'fieldcontainer',
							layout : {
								type : 'hbox',
								pack : 'start',
								align : 'stretch'
							},
							items : [ {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 130,
								labelWidth : 100,
								margin : '0 25 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'Payment Type',
								checked : true,
								name : 'isCheckPaymentType'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 130,
								labelWidth : 80,
								margin : '0 20 0 20',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'All Batches',
								checked : true,
								name : 'isShowAllBatches',
								reference : 'isShowAllBatchesCb'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 150,
								labelWidth : 120,
								margin : '0 20 0 20',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'Performance Type',
								name : 'isCheckPerformanceType'
							} ]
						}, {
							xtype : 'fieldcontainer',
							layout : {
								type : 'hbox',
								pack : 'start',
								align : 'stretch'
							},
							items : [ {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 130,
								labelWidth : 100,
								margin : '0 25 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'Cost Code',
								name : 'isCheckCostCode'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 130,
								labelWidth : 80,
								margin : '0 20 0 20',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'CPJN',
								name : 'isCheckCpjn'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 150,
								labelWidth : 120,
								margin : '0 20 0 20',
								inputValue : 1,
								uncheckedValue : 0,
								checked : true,
								fieldLabel : 'All Projects',
								name : 'isShowAllProjects',
								reference : 'isShowAllProjectsCb'
							}, {
								xtype : 'datefield',
								fieldLabel : 'From',
								labelWidth : 40,
								margin : '0 0 0 40',
								format : Helper.getDefaultDateFormat(),
								width : '20%',
								maxWidth : 150,
								name : 'workStartDateFrom'
							}, {
								xtype : 'datefield',
								fieldLabel : 'To',
								labelWidth : 20,
								margin : '0 0 0 60',
								format : Helper.getDefaultDateFormat(),
								width : '20%',
								maxWidth : 130,
								name : 'workStartDateTo'
							} ]
						} ],
						bbar : [ {
							xtype : 'button',
							text : 'Search',
							listeners : {
								click : 'onSearchBtnClick'
							}
						}, {
							xtype : 'button',
							text : 'Clear',
							listeners : {
								click : 'onClearBtnClick'
							}
						}, {
							xtype : 'button',
							text : 'CSV',
							listeners : {
								click : 'onCSVBtnClick'
							}
						}, {
							xtype : 'button',
							text : 'Clear Filter',
							cls : 'tbLblCls',
							margin : '0 0 0 10',
							iconCls : 'clearFilter-icon',
							iconAlign : 'left',
							scale : 'small',
							disabled : true,
							listeners : {
								click : 'onClearFilterBtnClick'
							}
						} ]
					}, {
						xtype : 'customgrid',
						region : 'center',
						viewConfig : {
							// based upon adjustment change the row color of grid row
							getRowClass :function(record, rowIndex, rowParams, store) {
								if (record.get('batchStatus') == 'Invoiced') {
									return 'bw-grid-cp';
								}
								if (record.get('isAdjustment') === 1) {
									if (record.get('isCheckNumbersAssigned') === 1) {
										return 'bw-grid-adjustment-cp';
									} else {
										return 'bw-grid-adjustment';
									}
								} else {
									if (record.get('isCheckNumbersAssigned') === 1) {
										return 'bw-grid-cp';
									} else {
										return 'bw-grid-open';
									}
								}
							}
						},
						reference : 'duplicatePaymentsGrid',
						enablePaging : {storeName : '{duplicatePaymentsList}'},
						titleText : 'Duplicate Payment Inquiry',
						columns : [ {
							xtype : 'rownumberer',
							minWidth : 60
						}, {
							text : 'Pay Card Id',
							dataIndex : 'timecardHeaderId',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Last Name',
							dataIndex : 'lastName',
							minWidth : 100
						}, {
							text : 'First Name',
							dataIndex : 'firstName',
							minWidth : 100
						}, {
							text : 'SSN',
							dataIndex : 'ssn',
							minWidth : 30
						}, {
							text : 'Project',
							dataIndex : 'projectName',
							minWidth : 40
						}, {
							text : 'Batch',
							dataIndex : 'batchId',
							minWidth : 40
						}, {
							text : 'Work Start Date',
							dataIndex : 'workStartDate',
							minWidth : 120
						}, {
							text : 'Performance Type',
							dataIndex : 'performanceType',
							minWidth : 140
						}, {
							text : 'Payment Type',
							dataIndex : 'paymentType',
							minWidth : 120
						}, {
							text : 'Cost Code',
							dataIndex : 'costCode',
							minWidth : 50
						}, {
							text : 'CPJN',
							dataIndex : 'clientProjectJobNumber',
							minWidth : 20
						}, {
							text : 'Units',
							dataIndex : 'payUnits',
							renderer : Ext.util.Format.numberRenderer('0.00'),
							minWidth : 35
						}, {
							text : 'Pay Rate',
							dataIndex : 'payRate',
							renderer : Ext.util.Format.numberRenderer('0.000000'),
							minWidth : 40
						}, {
							text : 'Pay Amount',
							dataIndex : 'payAmount',
							renderer : Ext.util.Format.numberRenderer('0.00'),
							minWidth : 80
						}, {
							text : 'Is Adjustment',
							dataIndex : 'isAdjustment',
							hidden : true,
							minWidth : 100
						}, {
							text : 'Check Numbers Assigned',
							dataIndex : 'isCheckNumbersAssigned',
							hidden : true,
							minWidth : 100
						}, {
							text : 'Batch Status',
							dataIndex : 'batchStatus',
							hidden : true,
							minWidth : 100
						} ],
						bind : {
							store : '{duplicatePaymentsList}'
						},
						split : true
					} ]
				});