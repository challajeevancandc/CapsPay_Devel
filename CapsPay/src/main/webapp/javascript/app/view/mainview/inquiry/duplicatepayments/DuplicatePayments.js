/**
 * Main's inquiry - DuplicatePayments view
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePayments',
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
						bodyPadding : 5,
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
								maxWidth : 110,
								labelWidth : 80,
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'Payment Type',
								checked : true,
								name : 'isPaymentType'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 110,
								labelWidth : 80,
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'All Batches',
								checked : true,
								name : 'isAllBatches'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 130,
								labelWidth : 105,
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'Performance Type',
								name : 'isPerformanceType'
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
								maxWidth : 110,
								labelWidth : 80,
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'Cost Code',
								name : 'isCostCode'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 110,
								labelWidth : 80,
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								fieldLabel : 'CPJN',
								name : 'isCPJN'
							}, {
								xtype : 'checkbox',
								width : '20%',
								maxWidth : 130,
								labelWidth : 105,
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								checked : true,
								fieldLabel : 'All Projects',
								name : 'isAllProjects'
							}, {
								xtype : 'datefield',
								fieldLabel : 'From',
								labelWidth : 40,
								margin : '0 0 0 10',
								format : Helper.getDefaultDateFormat(),
								width : '20%',
								maxWidth : 150,
								name : 'fromDate'
							}, {
								xtype : 'datefield',
								fieldLabel : 'To',
								labelWidth : 20,
								margin : '0 0 0 10',
								format : Helper.getDefaultDateFormat(),
								width : '20%',
								maxWidth : 130,
								name : 'toDate'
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
						} ]
					}, {
						xtype : 'customgrid',
						region : 'center',
						reference : 'duplicatePaymentsGrid',
						titleText : 'Duplicate Payment Inquiry',
						columns : [ {
							xtype : 'rownumberer',
							minWidth : 40
						}, {
							text : 'Idpay Card',
							dataIndex : 'id',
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
							dataIndex : 'batch',
							minWidth : 40
						}, {
							text : 'Work Start Date',
							dataIndex : 'workStartDate',
							minWidth : 120
						}, {
							text : 'Performance Type',
							dataIndex : 'occCode',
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
							dataIndex : 'cpjn',
							minWidth : 20
						}, {
							text : 'Units',
							dataIndex : 'PayUnits',
							minWidth : 35
						}, {
							text : 'Pay Rate',
							dataIndex : 'payRate',
							minWidth : 40
						}, {
							text : 'Pay Amount',
							dataIndex : 'payAmount',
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