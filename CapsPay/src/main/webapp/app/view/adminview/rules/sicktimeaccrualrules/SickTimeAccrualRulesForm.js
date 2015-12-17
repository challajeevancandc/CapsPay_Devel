/**
 * Admin's rules - Sick Time Accrual Rules form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'rules-sicktimeaccrualrulesform',
					bodyPadding : '5 0 5 10',
					isDuplicateBtn : true,
					autoScroll : true,
					/*defaults : {
						xtype : 'customtextfield',
						layout : 'anchor'
					},*/

					layout : {
						type : 'anchor'
					},
					fieldDefaults : {
						labelSeparator : ''
					},
					items : [
					/* hidden field is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'SickTimeAccrualRule Id',
						hidden : true,
						name : 'sickTimeAccrualRuleId',
						anchor : '70%'
					},

					// {
					// xtype : 'customtextfield',
					// fieldLabel : 'UpdateCount',
					// hidden : true,
					// name : 'updateCount',
					// anchor : '70%'
					// },

					/* eof the hidden field */
					{
						xtype : 'container',
						layout : 'column',
						items : [ {
							columnWidth : 0.50,
							xtype : 'container',
							maxWidth : 510,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [ {
								xtype : 'customtextfield',
								fieldLabel : 'Rule Name',
								labelWidth : 130,
								//anchor : '45%',
								//maxWidth : 300,
								allowBlank : false,
								maxLength : 45,
								reference : 'ruleNameCmb',
								name : 'ruleName'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'State',
								labelWidth : 130,
								//anchor : '35%',
								maxWidth : 250,
								name : 'state',
								bind : {
									store : '{stateList}'
								},
								listConfig : {
									minWidth : 50
								},
								valueField : 'state',
								displayField : 'state',
								queryMode : 'local'
							} ]
						}, {
							columnWidth : 0.25,
							xtype : 'container',
							maxWidth : 250,
							margin : '0 0 0 10',
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [ {
								xtype : 'checkbox',
								fieldLabel : 'Active',
								inputValue : 1,
								uncheckedValue : 0,
								width : 100,
								//margin : '0 0 0 10',
								name : 'isActive'
							}, {
								xtype : 'customtextfield',
								fieldLabel : 'City',
								//anchor : '35%',
								maxWidth : 300,
								maxLength : 60,
								//margin : '0 0 0 10',
								name : 'city'
							} ]
						} ]
					}, {
						xtype : 'container',
						layout : 'column',
						items : [ {
							columnWidth : 0.25,
							xtype : 'container',
							maxWidth : 250,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [ {
								xtype : 'datefield',
								fieldLabel : 'Effective Date',
								labelWidth : 130,
								//margin : '0 0 0 10',
								//width : '35%',
								allowBlank : false,
								maxWidth : 250,
								format : Helper.getDefaultDateFormat(),
								name : 'effectiveDate'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Min Work Hours',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
							/*	hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision:0,
								labelWidth : 130,
								maxWidth : 250,
								maxLength : 4,
								name : 'employeeMinimumWorkHours'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Min Employee Count',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,
								labelWidth : 130,
								maxWidth : 250,
								maxLength : 4,
								name : 'minimumEmployeeCount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Accrual Rate',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								/*hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision : 6,
								labelWidth : 130,
								maxWidth : 250,
								maxLength : 4,
								name : 'accrualRate'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Balance Carry Over',
								inputValue : 1,
								uncheckedValue : 0,
								//width : '35%',
								labelWidth : 130,
								maxWidth : 250,
								name : 'isBalanceCarryOver'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Carry On Rehire',
								inputValue : 1,
								uncheckedValue : 0,
								//width : '35%',
								labelWidth : 130,
								maxWidth : 250,
								name : 'isCarryOnRehire'
							} ]
						}, {
							columnWidth : 0.25,
							xtype : 'container',
							maxWidth : 250,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							margin : '0 0 0 10',
							items : [ {
								xtype : 'displayfield',
								fieldLabel : 'Blank',
								labelStyle : 'visibility : hidden ;'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Min Work Days',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								/*hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision:0,
								labelWidth : 130,
								maxLength : 4,
								maxWidth : 250,
								name : 'employeeMinimumWorkDays'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Max Employee Count',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,
								maxWidth : 250,
								labelWidth : 130,
								maxLength : 4,
								name : 'maximumEmployeeCount'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Min Accrual Hours',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								/*hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision:0,
								maxWidth : 250,
								labelWidth : 130,
								maxLength : 4,
								name : 'accrualMinimumHours'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Payout',
								inputValue : 1,
								uncheckedValue : 0,
								//width : '35%',
								maxWidth : 250,
								labelWidth : 130,
								name : 'isPayout'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Rehired Months',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,
								maxWidth : 250,
								labelWidth : 130,
								maxLength : 4,
								name : 'rehiredMonths'
							} ]
						}, {
							columnWidth : 0.25,
							xtype : 'container',
							maxWidth : 250,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							margin : '0 0 0 10',
							items : [ {
								xtype : 'displayfield',
								fieldLabel : 'Blank',
								labelStyle : 'visibility : hidden ;'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Min Weekly Work Hours',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								/*hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision:0,
								maxWidth : 250,
								labelWidth : 150,
								maxLength : 4,
								name : 'employeeMinimumWeeklyWorkHours'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Wait Period',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								/*hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision:0,
								maxWidth : 250,
								labelWidth : 150,
								maxLength : 4,
								name : 'waitPeriodDays'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Max Accrual Per Year',
								minValue : 0, //prevents negative numbers
								// Remove spinner buttons, and arrow key and mouse wheel listeners
								/*hideTrigger : true,
								keyNavEnabled : false,
								mouseWheelEnabled : false,
								allowDecimals : false,*/
								decimalPrecision:0,
								maxWidth : 250,
								labelWidth : 150,
								maxLength : 4,
								name : 'maximumAccrualPerYear'
							} ]
						} ]
					}

//					{
//						xtype : 'container',
//						layout : 'hbox',
//						padding : '5 5 0 0',
//						items : [ {
//							xtype : 'displayfield',
//							labelWidth : 130,
//							fieldLabel : 'Last updated By'
//						}, {
//							xtype : 'displayfield',
//							name : 'updateUser'
//						}, {
//							xtype : 'displayfield',
//							labelSeparator : '',
//							margin : '0 0 0 0',
//							labelWidth : 15,
//							fieldLabel : ' @ '
//						}, {
//							xtype : 'displayfield',
//							margin : '0 0 0 10',
//							name : 'updateDatetime'
//						} ]
//					}

					]
				});