/**
 * Eor - Void / Adjustments view .
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.mainview.eor.voidadjustment.VoidAdjustment',
				{
					extend : 'Ext.container.Container',
					xtype : 'eor-voidadjustment',
					title : 'Void / Adjustments',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.eor.voidadjustment.VoidAdjustmentModel',
							'CapsPay.view.mainview.eor.voidadjustment.VoidAdjustmentController',
							'CapsPay.view.mainview.eor.voidadjustment.EorEmployeeSearchWin' ],
					controller : 'eor-voidadjustment-viewctrl',
					viewModel : {
						type : 'eor-voidadjustment-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'voidAdjustmentGrid',
					formReference : 'voidAdjustmentForm',
					// End

					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								region : 'north',
								xtype : 'form',
								fieldDefaults : {
									labelSeparator : ''
								},
								reference : 'northVoidAdjustmentForm',
								layout : 'column',
								defaults : {
									width : '100%'
								},
								bodyPadding : 5,
								// flex : 1,
								split : true,
								items : [
										{
											columnWidth : 0.5,
											xtype : 'container',
											maxWidth : 450,
											items : [
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														fieldLabel : 'Employee SSN',
														labelWidth : 100,
														// cls :
														// 'fieldContainerCls',
														defaults : {
															labelSeparator : ''
														// labelAlign : 'top'
														},
														items : [ {
															columnWidth : .40,
															xtype : 'combo',
															selectOnFocus : true,
															valueField : 'searchType',
															displayField : 'searchBy',
															reference : 'empSearchCombo',
															value : 'SSN',
															queryMode : 'local',
															forceSelection : true,
															bind : {
																store : '{eorEmployeeSearchComboList}'
															},
															listConfig : {
																minWidth : 300
															},
															name : '',
															listeners : {
																change : 'onEmpSearchComboSelect'
															}
														}, {
															columnWidth : .25,
															//width : 100,
															xtype : 'textfield',
															margin : '0 0 0 10',
															reference : 'txtSSN',
															width : '100%',
															maxWidth : 100,
															name : 'ssn',
															maskType: 'ssn',
															maskRe: /[+0-9]/,
															listeners : {
																specialkey : 'onEnterKeyPressed'
															}
														},{
															columnWidth : .25,
															xtype : 'customtextfield',
															margin : '0 0 0 10',
															reference : 'txtEmployee',
															hidden : true,
															width : '100%',
															maxWidth : 100,
															name : '',
															listeners : {
																specialkey : 'onEnterKeyPressed'
															}
														},{
															columnWidth : .25,
															xtype : 'customtextfield',
															margin : '0 0 0 10',
															reference : 'txtEmployee1',
															hidden : true,
															width : '100%',
															maxWidth : 100,
															name : '',
															listeners : {
																specialkey : 'onEnterKeyPressed'
															}
														} ]
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Blank',
														margin : '-5 0 0 0',
													    style : 'visibility:hidden;',
												    	  fieldDefaults :{
												    		  labelSeparator : ''
												    	  }
													},
													{
														xtype : 'hiddenfield',
														margin : '0 0 0 10',
														reference : 'txtEorEmployeeId',
														width : '100%',
														maxWidth : 100,
														name : 'eorEmployeeId'
													},
													{
														columnWidth : .03,
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Project',
														labelWidth : 110,
														valueField : 'projectId',
														displayField : 'projectName',
														queryMode : 'local',
														forceSelection : true,
														width : '100%',
														maxWidth : 650,
														bind : {
															store : '{projectList}'
														},
														name : 'projectId'
													},
													{
														columnWidth : .03,
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Office',
														labelWidth : 110,
														valueField : 'id',
														displayField : 'processCenterName',
														queryMode : 'local',
														forceSelection : true,
														width : '100%',
														maxWidth : 650,
														bind : {
															store : '{officeList}'
														},
														name : 'officeId'
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Bank Account',
														labelWidth : 110,
														valueField : 'bankAccountId',
														displayField : 'bankName',
														queryMode : 'local',
														forceSelection : true,
														width : '100%',
														maxWidth : 650,
														bind : {
															store : '{bankAccountList}'
														},
														name : 'bankId'
													} ]
										},
										{
											columnWidth : 0.5,
											xtype : 'container',
											margin : '0 0 0 70',
											items : [
													{
														xtype : 'container',
														layout : 'column',
														items : [ {
															columnWidth : 0.8,
															xtype : 'container',
															defaults : {
																labelWidth : 150
															},
															items : [
																	{
																		xtype : 'displayfield',
																		fieldLabel : 'Current Employee',
																		reference : 'dspCurrentEmployee'
																	},
																	{
																		xtype : 'displayfield',
																		fieldLabel : 'Current Corporation',
																		style : 'margin-top : -10px ; ',
																		reference : 'dspCurrentCorporation'
																	} ]
														} ]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														fieldLabel : 'Invoice Group',
														labelWidth : 100,
														cls : 'fieldContainerCls',
														defaults : {
															labelSeparator : '',
															labelAlign : 'top'
														},
														items : [
																{
																	xtype : 'textfield',
																	fieldLabel : 'From',
																	margin : '0 0 0 10',
																	name : 'invoiceGroupIdFrom',
																	width : 120,
																	listeners : {
																		specialkey : 'onEnterKeyPressedVoidAdjust'
																	}
																},
																{
																	xtype : 'textfield',
																	fieldLabel : 'To',
																	margin : '0 0 0 10',
																	name : 'invoiceGroupIdTo',
																	width : 120,
																	listeners : {
																		specialkey : 'onEnterKeyPressedVoidAdjust'
																	}
																} ]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														fieldLabel : 'Batch',
														labelWidth : 100,
														cls : 'fieldContainerCls',
														defaults : {
															labelSeparator : ''
														},
														items : [
																{
																	xtype : 'textfield',
																	fieldLabel : '',
																	margin : '0 0 0 10',
																	name : 'batchIdFrom',
																	width : 120,
																	listeners : {
																		specialkey : 'onEnterKeyPressedVoidAdjust'
																	}
																},
																{
																	xtype : 'textfield',
																	fieldLabel : '',
																	margin : '0 0 0 10',
																	name : 'batchIdTo',
																	width : 120,
																	listeners : {
																		specialkey : 'onEnterKeyPressedVoidAdjust'
																	}
																} ]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														fieldLabel : 'Check Number',
														labelWidth : 100,
														cls : 'fieldContainerCls',
														defaults : {
															labelSeparator : ''
														},
														items : [
																{
																	xtype : 'textfield',
																	fieldLabel : '',
																	margin : '0 0 0 10',
																	name : 'checkNumberFrom',
																	width : 120,
																	listeners : {
																		specialkey : 'onEnterKeyPressedVoidAdjust'
																	}
																},
																{
																	xtype : 'textfield',
																	fieldLabel : '',
																	margin : '0 0 0 10',
																	name : 'checkNumberTo',
																	width : 120,
																	listeners : {
																		specialkey : 'onEnterKeyPressedVoidAdjust'
																	}
																} ]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														fieldLabel : 'Check Date',
														labelWidth : 100,
														cls : 'fieldContainerCls',
														defaults : {
															labelSeparator : ''
														},
														items : [
																{
																	xtype : 'datefield',
																	fieldLabel : '',
																	format : Helper.getDefaultDateFormat(),
																	margin : '0 0 0 10',
																	name : 'payDateFrom',
																	width : 120
																},
																{
																	xtype : 'datefield',
																	fieldLabel : '',
																	format : Helper.getDefaultDateFormat(),
																	margin : '0 0 0 10',
																	name : 'payDateTo',
																	maxWidth : 120
																} ]
													} ]
										} ]
							},
							{
								xtype : 'customgrid',
								region : 'center',
								reference : 'voidAdjustmentGrid',
								modelName : 'CapsPay.model.eor.VoidAdjustment',
								enablePaging : {
									storeName : '{voidAdjustmentList}'
								},
								tbar : [ {
									xtype : 'button',
									text : 'Clear Search',
									listeners : {
										click : 'onClearSearchBtnClick'
									}
								}, {
									xtype : 'button',
									text : 'Search',
									listeners : {
										click : 'onsSearchBtnClick'
									}
								}, {
									xtype : 'button',
									iconCls : 'refresh-icon',
									text : 'Refresh List',
									listeners : {
										click : 'onRefreshBtnClick'
									}
								} ],
								selType : 'checkboxmodel', // for checkbox
															// selection model
								columns : [
										{
											text : 'Bank Name',
											minWidth : 100,
											flex : 1,
											dataIndex : 'bankName'
										},
										{
											text : 'Check Numbers',
											minWidth : 110,
											dataIndex : 'checkNumbers',
											renderer : function(value, record) {
												record = record.record.data;
												var val = record.checkNumbersMinimum + '';
												if ((record.checkNumbersMaximum != 0) && (record.checkNumbersMaximum != record.checkNumbersMinimum)) {
													val = val + ' - ' + record.checkNumbersMaximum;
												}
												return val;
											}
										}, {
											text : 'SSN',
											minWidth : 50,
											dataIndex : 'ssn'
										}, {
											text : 'Employee Name',
											minWidth : 110,
											flex : 1,
											dataIndex : 'employeeName'
										}, {
											text : 'Pay Date',
											minWidth : 90,
											dataIndex : 'payDate'
										}, {
											text : 'Client',
											minWidth : 100,
											flex : 1,
											dataIndex : 'clientName'
										}, {
											text : 'Project',
											minWidth : 100,
											flex : 1,
											dataIndex : 'projectName'
										}, {
											text : 'Batch',
											minWidth : 100,
											dataIndex : 'batchId'
										}, {
											text : 'Batch Type',
											minWidth : 100,
											dataIndex : 'batchType'
										}, {
											text : 'Payment Type',
											minWidth : 100,
											dataIndex : 'paymentType'
										}, {
											text : 'Payment Status',
											minWidth : 100,
											dataIndex : 'paymentStatus'
										}, {
											text : 'Payment Amount',
											minWidth : 100,
											dataIndex : 'paymentAmount'
										}, {
											text : 'EOR Status',
											minWidth : 100,
											dataIndex : 'eorStatus'
										} ],
								bind : {
									store : '{voidAdjustmentList}'
								},
								flex : 1,
								split : true,
								listeners : {
									headerclick : 'onSelectedCheckBox'
								}
							},
							{
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								autoScroll : true,
								header : false,
								region : 'south',
								xtype : 'form',
								reference : 'southVoidAdjustmentForm',
								layout : 'vbox',
								defaults : {
									width : '100%'
								},
								fieldDefaults : {
									labelSeparator : ''
								},
								bodyPadding : 10,
								items : [
										{
											xtype : 'fieldcontainer',
											layout : 'hbox',
											items : [
													{
														columnWidth : 0.3,
														xtype : 'container',
														maxWidth : 500,
														items : [
																{
																	columnWidth : .03,
																	xtype : 'combo',
																	selectOnFocus : true,
																	fieldLabel : 'Adjustment Batch',
																	labelWidth : 110,
																	valueField : 'batchId',
																	displayField : 'batchDescription',
																	queryMode : 'local',
																	forceSelection : true,
																	width : '100%',
																	maxWidth : 350,
																	reference : 'cmbAdjustmentBatch',
																	bind : {
																		store : '{adjustmentBatchList}'
																	},
																	name : 'adjustmentBatchId'
																},
																{
																	columnWidth : .03,
																	xtype : 'displayfield',
																	fieldLabel : 'Adjustment Batch',
																	labelWidth : 110,
																	width : '100%',
																	maxWidth : 350,
																	hidden : true,
																	value : 'Not used by Wage Move',
																	reference : 'dspAdjustmentBatch',
																	name : 'adjustmentBatch'
																} ]
													},
													{
														columnWidth : 0.7,
														margin : '0 0 0 10',
														xtype : 'container',
														items : [
																{
																	columnWidth : .04,
																	xtype : 'combo',
																	selectOnFocus : true,
																	fieldLabel : 'Adjustment',
																	labelWidth : 114,
																	valueField : 'adjustmentId',
																	displayField : 'valueAdjustment',
																	queryMode : 'local',
																	forceSelection : true,
																	width : '100%',
																	maxWidth : 600,
																	reference : 'adjustmentCmb',
																	bind : {
																		store : '{adjustmentTypeComboList}'
																	},
																	listConfig : {
																		minWidth : 600
																	},
																	name : 'adjustment',
																	listeners : {
																		select : 'onAdjustmentTypeComboSelect'
																	}
																},
																{
																	xtype : 'fieldcontainer',
																	layout : 'hbox',
																	fieldLabel : 'Type of Void',
																	labelWidth : 114,
																	defaults : {
																		xtype : 'radiofield',
																		labelSeparator : ''
																	},
																	items : [
																			{
																				boxLabel : 'Void Check',
																				name : 'typeofVoid',
																				inputValue : '1',
																				reference : 'rdVoidCheck',
																				checked : true
																			},
																			{
																				boxLabel : 'Check cashed by correct employee',
																				name : 'typeofVoid',
																				inputValue : '2',
																				margin : '0 0 0 12',
																				reference : 'rdCheckCashedCorrect',
																				listeners : {
																					change : 'onCheckCashedCorrectChange'
																				}
																			},
																			{
																				boxLabel : 'Check cashed by wrong employee',
																				name : 'typeofVoid',
																				inputValue : '3',
																				margin : '0 0 0 12',
																				hidden : true,
																				reference : 'rdCheckCashedWrong'
																			} ]
																},
																{
																	xtype : 'fieldcontainer',
																	layout : 'hbox',
																	fieldLabel : '',
																	labelWidth : 114,
																	defaults : {
																		xtype : 'checkbox',
																		labelSeparator : ''
																	},
																	items : [
																			{
																				xtype : 'checkbox',
																				fieldLabel : 'Net Returned?',
																				labelWidth : 114,
																				width : 130,
																				inputValue : 1,
																				uncheckedValue : 0,
																				name : 'netReturned',
																				reference : 'cbNetReturned'
																			},
																			{
																				xtype : 'displayfield',
																				fieldLabel : 'Blank',
																				labelWidth : 82,
																				width : 82,
																				reference : 'dspBlank',
																				labelStyle : 'visibility:hidden;'
																			},
																			{
																				xtype : 'checkbox',
																				boxLabel : 'Reduce FWT To Avoid Recoup',
																				name : 'reduceAvoidRecoup',
																				reference : 'cbReduceFwtToAvoidRecoup',
																				checked : true,
																				inputValue : '1'
																			},
																			{
																				xtype : 'checkbox',
																				boxLabel : 'Reduce SWT To Avoid Recoup',
																				name : 'reduceAvoidRecoup',
																				reference : 'cbReduceSwtToAvoidRecoup',
																				checked : true,
																				inputValue : '2',
																				margin : '0 0 0 8'
																			} ]
																},
																{
																	xtype : 'checkboxgroup',
																	fieldLabel : 'Type of Adjustment',
																	labelWidth : 110,
																	// Arrange
																	// radio
																	// buttons
																	// into two
																	// columns,
																	// distributed
																	// vertically
																	columns : 3,
																	vertical : true,
																	items : [
																			{
																				boxLabel : 'Use Original Resident Address',
																				width : 190,
																				inputValue : '3',
																				disabled : true,
																				reference : 'cbOrigResidentAddress',
																				checked : true
																			},
																			{
																				boxLabel : 'Force MTF Refund',
																				width : 190,
																				inputValue : '3',
																				disabled : true,
																				reference : 'cbForceMTFRefund',
																				checked : false
																			},
																			{
																				boxLabel : 'Use Original Fed/State W4s',
																				width : 180,
																				inputValue : '4',
																				disabled : true,
																				reference : 'cbOrigFedStateW4',
																				checked : true
																			},
																			{
																				boxLabel : 'Force Garnishments Refund',
																				width : 200,
																				inputValue : '2',
																				disabled : true,
																				reference : 'cbForceGarnishmentsRefund',
																				checked : false
																			},
																			{
																				boxLabel : 'Refund Original Handling Fees',
																				width : 200,
																				disabled : true,
																				reference : 'cbRefundOrigFees',
																				inputValue : '5'
																			}/*,
																			{
																				boxLabel : 'Billing',
																				width : 180,
																				inputValue : '1',
																				disabled : true,
																				reference : 'cbBilling',
																				checked : true
																			},*/
																			
																			/*{
																				boxLabel : 'Billing',
																				width : 180,
																				inputValue : '1',
																				disabled : true,
																				reference : 'cbBilling',
																				checked : true
																			},
																			{
																				boxLabel : 'Use Original Fed/State W4s',
																				width : 180,
																				inputValue : '4',
																				disabled : true,
																				reference : 'cbOrigFedStateW4',
																				checked : true
																			},
																			{
																				boxLabel : 'EOR',
																				width : 200,
																				inputValue : '2',
																				disabled : true,
																				reference : 'cbEOR',
																				checked : true
																			},
																			{
																				boxLabel : 'Refund Original Handling Fees',
																				width : 200,
																				disabled : true,
																				reference : 'cbRefundOrigFees',
																				inputValue : '5'
																			},
																			{
																				boxLabel : 'Use Original Resident Address',
																				width : 190,
																				inputValue : '3',
																				disabled : true,
																				reference : 'cbOrigResidentAddress',
																				checked : true
																			},
																			{
																				boxLabel : 'Force MTF Refund',
																				width : 190,
																				inputValue : '3',
																				disabled : true,
																				reference : 'cbForceMTFRefund',
																				checked : false
																			}*/ ]
																},
																{
																	xtype : 'fieldcontainer',
																	layout : 'hbox',
																	fieldLabel : 'New SSN for wage move',
																	reference : 'targetSSNAllowed',
																	hidden : true,
																	labelWidth : 120,
																	defaults : {
																		labelSeparator : ''
																	},
																	items : [
																			{
																				xtype : 'textfield',
																				fieldLabel : '',
																				maxWidth : 100,
																				name : 'targetssn',
																				reference : 'txtTargetssn',
																				listeners : {
																					specialkey : 'onTargetEnterKeyPressed'
																				}
																			},
																			{
																				xtype : 'hiddenfield',
																				margin : '0 0 0 10',
																				reference : 'txtTargetEorEmployeeId',
																				width : '100%',
																				maxWidth : 100,
																				name : 'targetEorEmployeeId'
																			},
																			{
																				xtype : 'button',
																				iconCls : 'magnifier-icon',
																				tooltip : 'Find EorEmployee',
																				listeners : {
																					click : 'onTargetEorEmployeeBtnClick'
																				}
																			},
																			{
																				columnWidth : 0.8,
																				xtype : 'container',
																				defaults : {
																					labelWidth : 150
																				},
																				items : [
																						{
																							xtype : 'displayfield',
																							fieldLabel : 'Target Employee',
																							reference : 'dspTargetEmployee'
																						},
																						{
																							xtype : 'displayfield',
																							fieldLabel : 'Target Corporation',
																							reference : 'dspTargetCorporation'
																						} ]
																			} ]
																} ]
													} ]
										},
										{
											xtype : 'fieldcontainer',
											layout : {
												type : 'column',
												align : 'stretch'
											},

											items : [
													{
														columnWidth : 0.3,
														xtype : 'container',
														maxWidth : 420,
														items : [
																{
																	xtype : 'customtextarea',
																	fieldLabel : 'Batch Notes',
																	labelWidth : 130,
																	width : '100%',
																	maxLength : 255,
																	labelAlign : 'top',
																	name : 'batchNotes',
																	reference : 'txtBatchNotes',
																	allowBlank : false
																},
																{
																	xtype : 'button',
																	text : 'Perform Void/Adjustment',
																	listeners : {
																		click : 'onPerformVoidAdjustmentBtnClick'
																	}
																} ]
													},
													{
														columnWidth : 0.3,
														margin : '0 0 0 10',
														xtype : 'container',
														maxWidth : 430,
														items : [ {
															xtype : 'customtextarea',
															fieldLabel : 'Customer Notes',
															labelAlign : 'top',
															labelWidth : 130,
															width : '100%',
															maxLength : 255,
															reference : 'txtCustomerNotes',
															name : 'customerNotes'
														} ]
													} ]
										} ]
							} ]

				});