/**
 * Timecard deduction window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.deduction.Deduction', {
					extend : 'Ext.window.Window',
					requires : [
							'Ext.window.Window',
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.timecard.deduction.DeductionModel',
							'CapsPay.view.timecard.deduction.DeductionController',
							'CapsPay.view.common.CustomForm' ],
					viewModel : {
						type : 'timecard-deduction-viewmodel'
					},
					controller : 'timecard-deduction-viewctrl',

					gridReference : 'deductionWindowGrid',
					formReference : 'timecardDeductionForm',
					layout : 'border',
					modal : true,
					autoShow : true,
					closable : true,
					width : 950,
					height : 600,
					title : 'TimeCard Deductions',
					items : [
							{
								region : 'center',
								xtype : 'grid',
								modelName : 'CapsPay.model.timecard.Deduction',
								// this model name property is used to add
								// column level filter based
								// upon model data type
								reference : 'deductionWindowGrid',
								flex : 1,
								autoScroll : true,
								// title : 'TimeCard Deductions',
								columns : [
										{
											xtype : 'rownumberer',
											resizable : true,
											width : 40
										},
										{
											text : 'Timecard Deduction Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'timecardDeductionId'
										},
										{
											text : 'Timecard Header Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'timecardHeaderId'
										},
										{
											text : 'Deduction Type Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'deductionTypeId'
										},
										{
											text : 'EOR Employee Deduction Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'eorEmployeeDeductionId'
										},
										{
											text : 'Contract Union Deduction Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'contractUnionDeductionId'
										},
										{
											text : 'Batch Deduction Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'batchDeductionId'
										},
										{
											text : 'Vendor Id',
											hidden : true,
											minWidth : 100,
											dataIndex : 'vendorId'
										},
										{
											text : 'Date',
											hidden : true,
											minWidth : 100,
											dataIndex : 'deductionDate',
											renderer : function(value) {
												if(value == '1900-01-01') {
													value = ''; 
												}
												return value;
											}
										},
										{
											text : 'Deduction Type',
											hidden : true,
											minWidth : 100,
											dataIndex : 'timecardDeductionType'
										},
										{
											text : 'Description',
											minWidth : 200,
											flex : 1,
											dataIndex : 'deductionType'
										},
										{
											text : 'Calc On',
											minWidth : 100,
											flex : 1,
											dataIndex : 'calculatedOn',
											renderer : function(value, metaData, record) {
												var calculatedOn = record.get('calculatedOn');
												var calculateDescription = "";
												if(calculatedOn == "F") {
													calculateDescription = "Flat";
												} else if(calculatedOn == "D") {
													calculateDescription = "Day";
												}  else if(calculatedOn == "H") {
													calculateDescription = "Hours";
												} else if(calculatedOn == "STH") {
													calculateDescription = "Straight Time Hours";
												} else if(calculatedOn == "STG") {
													calculateDescription = "Straight Time Gross";
												} else if(calculatedOn == "SG") {
													calculateDescription = "Scale Gross";
												} else if(calculatedOn == "PG") {
													calculateDescription = "Pensionable Gross";
												} else if(calculatedOn == "TG") {
													calculateDescription = "Taxable Gross";
												} else if(calculatedOn == "G") {
													calculateDescription = "Gross";
												}
												return calculateDescription;
											}
										},
										{
											text : 'Calc By',
											minWidth : 100,
											flex : 1,
											dataIndex : 'calculateBy',
											renderer : function(value, metaData, record) {
												var calculateBy = record.get('calculateBy');
												if (calculateBy == null || Ext.isEmpty(calculateBy))
													return "";
												else 
													return calculateBy == 'P' ? 'Percentage' : 'Flat';
											}
										}, 
										{
											text : 'Calc Rate',
											minWidth : 100,
											flex : 1,
											renderer : Ext.util.Format.numberRenderer('0.0000'),
											dataIndex : 'calculateRate'
										},
										{
											text : 'Calculated On',
											minWidth : 100,
											flex : 1,
											renderer : Ext.util.Format.numberRenderer('0.00'),
											dataIndex : 'amountCalculatedOn'
										},
										{
											text : 'Amount',
											minWidth : 100,
											flex : 1,
											renderer : Ext.util.Format.numberRenderer('0.00'),
											dataIndex : 'amount'
										},
										{
											text : 'Note',
											hidden : true,
											minWidth : 100,
											dataIndex : 'note'
										},
										{
											text : '1 Time',
											hidden : true,
											minWidth : 100,
											dataIndex : 'isOneTimeDeduction'
										},
										{
											text : 'Billable',
											hidden : true,
											minWidth : 100,
											renderer : function(value) {
												return value == 1 ? 'Yes' : 'No';
											},
											dataIndex : 'isBillableDeduction'
										}, {
											text : 'Not Taken',
											hidden : true,
											minWidth : 100,
											dataIndex : 'isNotTaken'
										}, {
											text : 'Pre Tax',
											hidden : true,
											minWidth : 40,
											dataIndex : 'preTax'
										}, {
											text : 'Priority',
											minWidth : 100,
											dataIndex : 'priority'
										}, {
											text : 'UpdateCount',
											hidden : true,
											minWidth : 100,
											dataIndex : 'updateCount'
										}, {
											text : 'TK1 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk1Column',
											dataIndex : 'tk1Value'
										}, {
											text : 'TK2 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk2Column',
											dataIndex : 'tk2Value'
										}, {
											text : 'TK3 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk3Column',
											dataIndex : 'tk3Value'
										}, {
											text : 'TK4 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk4Column',
											dataIndex : 'tk4Value'
										}, {
											text : 'TK5 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk5Column',
											dataIndex : 'tk5Value'
										}, {
											text : 'TK6 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk6Column',
											dataIndex : 'tk6Value'
										}, {
											text : 'TK7 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk7Column',
											dataIndex : 'tk7Value'
										}, {
											text : 'TK8 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk8Column',
											dataIndex : 'tk8Value'
										}, {
											text : 'TK9 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk9Column',
											dataIndex : 'tk9Value'
										}, {
											text : 'TK10 Val',
											minWidth : 100,
											hidden : true,
											reference : 'tk10Column',
											dataIndex : 'tk10Value'
										}, {
											text : 'Client Prod Job Number Id',
											minWidth : 100,
											hidden : true,
											dataIndex : 'clientProductionJobNumberId'
										}, {
											text : 'BatchType',
											minWidth : 100,
											hidden : true,
											dataIndex : 'batchType'
										} ],
								bind : {
									store : '{timecardDeductionList}'
								},
								listeners : {
									itemclick : 'onDeductionSelect'
								},
								flex : 1
							},
							{
								xtype : 'form',
								// id : 'expenseCSS',
								region : 'south',
								url : 'deductionController/saveOrUpdateTimecardDeduction',
								flex : 2,
								maxHeight : 500,
								scrollable : true,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'timecardDeductionForm',
								layout : 'anchor',
								bodyPadding : 5,
								tbar : [ {
									xtype : 'button',
									text : 'Clear',
									reference : 'clearButton',
									handler : 'onClearBtnClick'
								}, {
									xtype : 'button',
									text : 'Save',
									reference : 'saveButton',
									handler : 'onSaveValidateForm'
								}, {
									xtype : 'button',
									text : 'Delete',
									reference : 'deleteButton',
									handler : 'onDeleteBtnClick'
								}, {
									xtype : 'button',
									text : 'Refresh List',
									handler : 'onRefreshListBtnClick'
								}, {
									xtype : 'button',
									text : 'Close',
									handler : 'onCloseBtnClick'
								} ],
								items : [
										{
											xtype : 'fieldcontainer',
											anchor : '100%',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												margin : '0 0 0 0'
											},
											items : [
													{ // for save or Update
														xtype : 'hiddenfield',
														name : 'timecardDeductionId'
													},
													{ // for save or Update
														xtype : 'hiddenfield',
														name : 'updateCount'
													},
													{ // for save or Update
														xtype : 'hiddenfield',
														name : 'createDatetime'
													},
													{
														xtype : 'hiddenfield',
														reference : 'eorEmployeeDeductionIdField',
														name : 'eorEmployeeDeductionId'
													},
													{
														xtype : 'hiddenfield',
														reference : 'contractUnionDeductionIdField',
														name : 'contractUnionDeductionId'
													},
													{
														xtype : 'hiddenfield',
														reference : 'batchDeductionIdField',
														name : 'batchDeductionId'
													},
													{
														xtype : 'datefield',
														reference : 'deductionDateField',
														format : 'Y-m-d',
														name : 'deductionDate',
														hidden : true
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Type',
														reference : 'deductionTypeCodeField',
														submitValue : false,
														hidden : true
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														allowBlank : false,
														labelWidth : 120,
														valueField : 'deductionTypeId',
														displayField : 'deductionType',
														queryMode : 'local',
														fieldLabel : 'Type',
														width : '35%',
														maxWidth : 250,
														reference : 'deductionTypeCombo',
														name : 'deductionTypeId',
														bind : {
															store : '{deductionTypeComboList}'
														},
														listeners : {
															select : 'onDeductionTypeSelect'
														}
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Description',
														margin : '0 0 0 10',
														width : '65%',
														maxWidth : 600,
														reference : 'dspDescription',
														name : 'deductionType'
													} ]
										},
										{
											xtype : 'fieldcontainer',
											anchor : '100%',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												margin : '0 0 0 0'
											},
											items : [
													{
														xtype : 'combo',
														selectOnFocus : true,
														allowBlank : false,
														fieldLabel : 'Calculate On',
														valueField : 'calculatedOn',
														displayField : 'calculatedOnDescription',
														queryMode : 'local',
														width : '35%',
														maxWidth : 250,
														name : 'calculatedOn',
														reference : 'calculatedOnCombo',
														labelWidth : 120,
														bind : {
															store : '{calculatedOnComboList}'
														},
														listeners : {
															select : 'onCalculateOnSelect'
														}
													},
													{
														xtype : 'combo',
														fieldLabel : 'Calculate By',
														allowBlank : false,
														valueField : 'calculateBy',
														displayField : 'calculateByDescription',
														queryMode : 'local',
														margin : '0 0 0 10',
														width : '25%',
														maxWidth : 200,
														labelWidth : 80,
														name : 'calculateBy',
														reference : 'calculateByCombo',
														bind : {
															store : '{calculateByComboList}'
														}
													},
													{
														xtype : 'numberfield',
														fieldLabel : 'Rate',
														margin : '0 0 0 10',
														labelWidth : 50,
														maxWidth : 120,
														width : '25%',
														value : '',
														hideTrigger: true,
												        keyNavEnabled: false,
												        mouseWheelEnabled: false,
												        allowNegative: false,
												        allowDecimals : true,
												        decimalSeparator : '.',
												        decimalPrecision : 4,
														name : 'calculateRate',
														reference : 'rateField',
														maxValue : 9999999,
														maxLength : 14
													},
													{
														xtype : 'customnumberfield',
														fieldLabel : 'Calculated On',
														margin : '0 0 0 10',
														decimalPrecision : 2,
														width : '25%',
														maxWidth : 150,
														labelWidth : 80,
														maxValue : 999999999,
														maxLength : 14,
														disabled : true,
														name : 'amountCalculatedOn',
														value : '0.00'
													},
													{
														xtype : 'customnumberfield',
														fieldLabel : 'Amount',
														margin : '0 0 0 10',
														decimalPrecision : 2,
														width : '25%',
														maxWidth : 150,
														maxValue : 9999999,
														labelWidth : 50,
														value : '0.00',
														maxLength : 13,
														disabled : true,
														reference : 'amountField',
														name : 'amount'
													} ]
										},
										{
											xtype : 'fieldcontainer',
											anchor : '100%',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												// labelAlign : 'top',
												margin : '0 0 0 0'
											},
											items : [
													{
														xtype : 'displayfield',
														fieldLabel : 'Billable Deduction',
														width : '35%',
														labelWidth : 120,
														maxWidth : 250,
														reference : 'billableDeduction',
														name : 'isBillableDeduction'
													},
													{
														xtype : 'checkbox',
														fieldLabel : 'Is Not Taken',
														margin : '0 0 0 10',
														width : '25%',
														inputValue : 1,
														uncheckedValue : 0,
														labelWidth : 80,
														maxWidth : 160,
														name : 'isNotTaken'
													},
													{
														xtype : 'checkbox',
														fieldLabel : 'Zero Net Check',
														margin : '0 0 0 10',
														labelWidth : 90,
														inputValue : 1,
														uncheckedValue : 0,
														width : '25%',
														maxWidth : 120,
														name : 'isZeroNetCheck',
														reference : 'zeroNetCheckBox',
														listeners : {
															change : 'onZeroNetChange'
														}
													},
													{
														xtype : 'combo',
														fieldLabel : 'Client Prod Job Num',
														margin : '0 0 0 10',
														labelWidth : 120,
														reference : 'clientProdjobNumberCombo',
														maxWidth : 250,
														bind : {
															store : '{clientProdJobNumberComboList}'
														},
														valueField : 'clientProductionJobNumberId',
														displayField : 'productionJobNumber',
														tpl : Ext
																.create(
																		'Ext.XTemplate',
																		'<tpl for=".">',
																		'<div class="x-boundlist-item">',
																		'{productionJobNumber} - {description}',
																		'</div>',
																		'</tpl>'),
														queryMode : 'local',
														name : 'clientProductionJobNumberId'
													} ]
										},
										{
											xtype : 'fieldset',
											width : 690,
											title : 'Tracking keys',
											reference : 'trackingKeysFieldSet',
											layout : 'vbox',
											items : [ {
												xtype : 'fieldcontainer',
												layout : 'hbox',
												defaults : {
													labelSeparator : '',
													labelAlign : 'top',
													margin : '0 5 0 0',
													width : 120
												},
												items : [ {
													xtype : 'textfield',
													fieldLabel : 'TK1',
													reference : 'tk1Name',
													name : 'tk1Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK2',
													reference : 'tk2Name',
													name : 'tk2Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK3',
													reference : 'tk3Name',
													name : 'tk3Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK4',
													reference : 'tk4Name',
													name : 'tk4Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK5',
													reference : 'tk5Name',
													name : 'tk5Value'
												} ]
											}, {
												xtype : 'fieldcontainer',
												layout : 'hbox',
												defaults : {
													labelSeparator : '',
													labelAlign : 'top',
													margin : '0 5 0 0',
													width : 120
												},
												items : [ {
													xtype : 'textfield',
													fieldLabel : 'TK6',
													reference : 'tk6Name',
													name : 'tk6Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK7',
													reference : 'tk7Name',
													name : 'tk7Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK8',
													reference : 'tk8Name',
													name : 'tk8Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK9',
													reference : 'tk9Name',
													name : 'tk9Value'
												}, {
													xtype : 'textfield',
													fieldLabel : 'TK10',
													reference : 'tk10Name',
													name : 'tk10Value'
												} ]
											} ]
										},
										{
											xtype : 'panel',
											margin : '10 0 10 0',
											html : "<b>If expected Deductions are not listed read the following Deductions will only appear when their Effective Date is on or before the Batch Due Date (Invoice Date) In addition EOR Employee Deductions will only appear after the SSN has been mapped also, Union Deductions will only appear when they match the Employee's Union Finally, check the Deduction has not been limited to a Client</b>"
										},
										{
											xtype : 'fieldcontainer',
											//anchor : '100%',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												margin : '0 0 0 0'
											}
										/*,
													items : [ {
														xtype : 'textfield',
														labelWidth : 120,
														fieldLabel : 'Bank Account',
														width : '35%',
														maxWidth : 275,
														name : 'bankAccount'
													}, {
														xtype : 'textfield',
														labelWidth : 120,
														margin : '0 0 0 10',
														fieldLabel : 'Bank Route',
														width : '35%',
														maxWidth : 250,
														name : 'bankRoute'
													}]*/
										},
										{
											xtype : 'fieldcontainer',
											anchor : '100%',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												margin : '0 0 0 0'
											},
											items : [
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														anchor : '35%',
														defaults : {
															labelSeparator : '',
															margin : '0 0 0 0'
														},
														items : [
																{
																	xtype : 'textfield',
																	labelWidth : 120,
																	fieldLabel : 'Vendor Number',
																	//width : '35%',
																	reference : 'txtVendorNumber',
																	maxWidth : 250,
																	name : 'vendorNumber',
																	listeners : {
																		'change' : 'onVendorNumberChange',
																		'specialkey' : 'onVendorEnter'
																	}
																},
																{
																	xtype : 'hiddenfield',
																	fieldLabel : 'vendorId',
																	hidden : true,
																	name : 'vendorId',
																	reference : 'txtVendorId'
																},
																{
																	xtype : 'button',
																	iconCls : 'magnifier-icon',
																	width : 25,
																	height : 25,
																	tooltip : 'Find Vendor',
																	listeners : {
																		click : 'onFindVendorBtnClick'
																	}
																} ]
													},
													{
														xtype : 'displayfield',
														labelWidth : 120,
														margin : '0 0 0 10',
														fieldLabel : 'Vendor Name',
														width : '65%',
														maxWidth : 400,
														reference : 'txtVendorName',
														name : 'vendorName'
													} ]
										}, {
											xtype : 'customtextarea',
											anchor : '100%',
											maxWidth : 535,
											labelWidth : 120,
											fieldLabel : 'Notes',
											name : 'note'
										}, {
											xtype : 'container',
											layout : 'hbox',
											padding : '5 5 0 0',
											items : [ {
												xtype : 'displayfield',
												labelWidth : 120,
												fieldLabel : 'Last updated By'
											}, {
												xtype : 'displayfield',
												name : 'userId'
											}, {
												xtype : 'displayfield',
												labelSeparator : '',
												margin : '0 0 0 10',
												labelWidth : 15,
												fieldLabel : ' @ '
											}, {
												xtype : 'displayfield',
												margin : '0 0 0 10',
												name : 'updateDatetime'
											} ]
										} ]
							}
					],
					listeners : {
						afterrender : 'onDeductionViewRender'
					}
				});