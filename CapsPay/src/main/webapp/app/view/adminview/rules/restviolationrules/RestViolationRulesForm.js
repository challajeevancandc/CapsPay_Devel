/**
 * Admin's rules - Rest Violation Rules form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-restviolationrulesform',
	bodyPadding : '5 10 5 10',
	isDuplicateBtn : true,
	autoScroll : true,
	defaults : {
		xtype : 'customtextfield'
	},
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [{
		xtype : 'fieldset',
		width : 900,
		border : false,
		layout : {
			type : 'vbox',
			align : 'stretch'
		},
		items : [{
			xtype : 'form',
			reference : 'restViolationRuleForm',
			border : false,
			autoHeight : true,
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'hiddenfield',
				name : 'restViolationRuleId'
			}, {
				xtype : 'hiddenfield',
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Rule Name',
					width : '100%',
					maxWidth : 600,
					maxLength : 45,
					reference : 'ruleNameField',
					allowBlank : false,
					name : 'ruleName'
				}, {
					xtype : 'checkbox',
					margin : '0 0 0 20',
					labelWidth : 60,
					fieldLabel : 'Is Active',
					reference : 'isActive',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isActive'
				}]
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				grow : true,
				height : 40,
				width : '100%',
				maxLength : 255,
				maxWidth : 600,
				allowBlank : false,
				name : 'description'
			}]
		}]
	}, {
		xtype : 'fieldset',
		style : 'padding-top : 5px;',
		width : 900,
		layout : {
			type : 'vbox',
			align : 'stretch'
		},
		items : [{
			xtype : 'form',
			reference : 'restViolationRuleDetailForm',
			border : false,
			autoHeight : true,
			items : [{
				xtype : 'hiddenfield',
				name : 'restViolationRuleDetailId'
			}, {
				xtype : 'hiddenfield',
				name : 'restViolationRuleId'
			}, {
				xtype : 'fieldcontainer',
				margin : '2 0 0 0',
				layout : 'column',
				items : [{
					columnWidth : .30,
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						maxWidth : 200
					},
					items : [{
						xtype : 'datefield',
						maxWidth : 260,
						fieldLabel : 'Effective Date',
						allowBlank : false,
						format : Helper.getDefaultDateFormat(),
						reference : 'effectiveDate',
						name : 'effectiveDate'
					}, {
						xtype : 'numberfield',
						hideTrigger : true,
						maxLength : 4,
						minValue : 0,
						allowDecimals : false,
						fieldLabel : 'Interval',
						name : 'interval'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Allow Overrides',
						inputValue : 1,
						uncheckedValue : 0,
						name : 'allowOverrides'
					}]
				}, {
					columnWidth : .30,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'effectiveDate',
						displayField : 'effectiveDate',
						queryMode : 'local',
						bind : {
							store : '{restViolationRuleEffectiveDateComboList}'
						},
						submitValue : false,
						maxWidth : 220,
						labelStyle : 'visibility:hidden',
						fieldLabel : 'blank',
						labelWidth : 110,
						reference : 'effectiveDateList',
						name : 'effectiveDate',
						listeners : {
							select : 'onEffectiveDateSelect'
						}
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						fieldLabel : 'RV Cap',
						labelWidth : 110,
						maxWidth : 220,
						maxLength : 10,
						minValue : 0,
						name : 'rvTotalCap'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'RV Multiplier Cap',
						labelWidth : 110,
						// anchor : '35%',
						maxWidth : 200,
						valueField : 'rvMultiplierCap',
						displayField : 'rvMultiplierCapDesc',
						queryMode : 'local',
						bind : {
							store : '{rvMultiplierCapList}'
						},
						name : 'rvMultiplierCap'
					}]
				}, {
					columnWidth : .30,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'container',
						layout : 'column',
						items : [{
							columnWidth : .25,
							xtype : 'container',
							maxWidth : 70,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [{
								xtype : 'displayfield',
								submitValue : false,
								labelWidth : 62,
								height : 20,
								fieldLabel : 'Incl Travel'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'AM',
								labelWidth : 20,
								inputValue : 1,
								uncheckedValue : 0,
								reference : 'includeTravelAmCheckBox',
								name : 'includeTravelAm'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'PM',
								labelWidth : 20,
								inputValue : 1,
								uncheckedValue : 0,
								reference : 'includeTravelPmCheckBox',
								name : 'includeTravelPm'
							}]
						}, {
							columnWidth : .35,
							xtype : 'container',
							maxWidth : 75,
							margin : '0 0 0 10',
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [{
								xtype : 'displayfield',
								submitValue : false,
								height : 20,
								fieldLabel : 'Incl Makeup'
							}, {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0,
								reference : 'includeMakeupAmCheckBox',
								name : 'includeMakeupAm'
							}, {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0,
								reference : 'includeMakeupPmCheckBox',
								name : 'includeMakeupPm'
							}

							]
						}, {
							columnWidth : .30,
							xtype : 'container',
							maxWidth : 70,
							margin : '0 0 0 10',
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [

							{
								xtype : 'displayfield',
								height : 20,
								submitValue : false,
								fieldLabel : 'Adj Hrs'
							}, {
								xtype : 'customnumberfield',
								hideTrigger : true,
								maxLength : 6,
								minValue : 0,
								name : 'amAdjustmentHours'
							}, {
								xtype : 'customnumberfield',
								hideTrigger : true,
								maxLength : 6,
								minValue : 0,
								name : 'pmAdjustmentHours'
							}

							]
						}

						]
					}]
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'column',
				items : [{
					columnWidth : .30,
					xtype : 'container',
					// margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Calc On Elapsed',
						inputValue : 1,
						uncheckedValue : 0,
						name : 'calcOnElapsed'
					}]
				}, {
					columnWidth : .30,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Portal to Portal',
						labelWidth : 110,
						inputValue : 1,
						uncheckedValue : 0,
						reference : 'portalToPortalCheckBox',
						name : 'portalToPortal'
					}]
				}, {
					columnWidth : .30,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Commercial Multi-Band',
						labelWidth : 152,
						inputValue : 1,
						uncheckedValue : 0,
						name : 'isMultiBand'
					}]
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'column',
				items : [{
					columnWidth : .30,
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					defaults : {
						maxWidth : 200
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						maxWidth : 220,
						fieldLabel : 'blank',
						labelStyle : 'visibility : hidden;',
						value : 'Period Hrs'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Daily Band 1',
						hideTrigger : true,
						maxValue : 99,
						maxLength : 5,
						minValue : 0,
						reference : 'dailyBand1',
						name : 'band1Daily'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Daily Band 2',
						hideTrigger : true,
						maxValue : 99,
						maxLength : 5,
						minValue : 0,
						reference : 'dailyBand2',
						name : 'band2Daily'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Daily Band 3',
						hideTrigger : true,
						maxValue : 99,
						maxLength : 5,
						minValue : 0,
						reference : 'dailyBand3',
						name : 'band3Daily'
					}]
				}, {
					columnWidth : .25,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Penalty Dur'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbRule1DurationDaily',
						name : 'rule1DurationDaily',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbRule2DurationDaily',
						name : 'rule2DurationDaily',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbRule3DurationDaily',
						name : 'rule3DurationDaily',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}]
				}, {
					columnWidth : .17,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Penalty Pymt'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						maxWidth : 250,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						reference : 'cmbRule1PaymentDaily',
						listeners : {
							change : 'onPenalityPaymentSelect1'
						},
						name : 'rule1PaymentDaily'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						maxWidth : 250,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						reference : 'cmbRule2PaymentDaily',
						listeners : {
							change : 'onPenalityPaymentSelect2'
						},
						name : 'rule2PaymentDaily'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						maxWidth : 250,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						reference : 'cmbRule3PaymentDaily',
						listeners : {
							change : 'onPenalityPaymentSelect3'
						},
						name : 'rule3PaymentDaily'
					}]
				},
				 {
					columnWidth : .08,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Flat Amt'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'flat1',
						reference : 'flat1'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'flat2',
						reference : 'flat2'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'flat3',
						reference : 'flat3'
					}]
				},
				 {
					columnWidth : .12,
					xtype : 'container',
					margin : '0 0 0 5',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Multiple Intervals'
					}, {xtype : 'fieldcontainer',
						layout : 'hbox',
						items : [{
							xtype : 'checkbox',
							//margin : '0 0 20 0',
							reference : 'isInterval1',
							name : 'isInterval1',
							inputValue : 1,
							uncheckedValue : 0,
							width : '25%',
							maxWidth : 600,
							maxLength : 45,
							listeners : {
								change : 'onMultipleIntervalCheck'
							}

						}, {
							xtype : 'numberfield',
							//margin : '0 0 20 0',
							width : '70%',
							hideTrigger : true,
							maxLength : 4,
							//maxValue : 9999.99,
							minValue : 0,
							disabled : true,
							name : 'interval1',
							reference : 'interval1'
						}]
					}, {
						xtype : 'fieldcontainer',
						layout : 'hbox',
						items : [{
							xtype : 'checkbox',
							//margin : '0 0 20 0',
							reference : 'isInterval2',
							name : 'isInterval2',
							inputValue : 1,
							uncheckedValue : 0,
							width : '25%',
							maxWidth : 600,
							maxLength : 45,
							listeners : {
								change : 'onMultipleIntervalCheck'
							}

						}, {
							xtype : 'numberfield',
							//margin : '0 0 20 0',
							width : '70%',
							hideTrigger : true,
							maxLength : 4,
							//maxValue : 9999.99,
							minValue : 0,
							disabled : true,
							name : 'interval2',
							reference : 'interval2'
						}]
					}, {
						xtype : 'fieldcontainer',
						layout : 'hbox',
						items : [{
							xtype : 'checkbox',
							//margin : '0 0 20 0',
							reference : 'isInterval3',
							name : 'isInterval3',
							inputValue : 1,
							uncheckedValue : 0,
							width : '25%',
							maxWidth : 600,
							maxLength : 45,
							listeners : {
								change : 'onMultipleIntervalCheck'
							}

						}, {
							xtype : 'numberfield',
							//margin : '0 0 20 0',
							width : '70%',
							hideTrigger : true,
							maxLength : 4,
							//maxValue : 9999.99,
							minValue : 0,
							disabled : true,
							name : 'interval3',
							reference : 'interval3'
						}]
					}]
				},
				{
					columnWidth : .08,
					xtype : 'container',
					margin : '0 0 0 5',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Rest Period'
					}, 
					{xtype : 'fieldcontainer',
						layout : 'hbox',
						items : [{
							xtype : 'customnumberfield',
							//margin : '0 0 20 0',
							width : '70%',
							hideTrigger : true,
							maxLength : 7,
							//maxValue : 9999.99,
							minValue : 0,
							disabled : true,
							name : 'restPeriod1',
							reference : 'restPeriod1'
					}]
					}, {
						xtype : 'fieldcontainer',
						layout : 'hbox',
						items : [{
							xtype : 'customnumberfield',
							//margin : '0 0 20 0',
							width : '70%',
							hideTrigger : true,
							maxLength : 7,
							//maxValue : 9999.99,
							minValue : 0,
							disabled : true,
							name : 'restPeriod2',
							reference : 'restPeriod2'
						}]
					}, {
						xtype : 'fieldcontainer',
						layout : 'hbox',
						items : [{
							xtype : 'customnumberfield',
							//margin : '0 0 20 0',
							width : '70%',
							hideTrigger : true,
							maxLength : 7,
							//maxValue : 9999.99,
							minValue : 0,
							disabled : true,
							name : 'restPeriod3',
							reference : 'restPeriod3'
						}]
					}]	
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'column',
				items : [{
					columnWidth : .30,
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					defaults : {
						maxWidth : 200
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Duration',
						labelStyle : 'visibility : hidden;',
						value : 'Duration'
					}, {
						fieldLabel : 'Weekly 5day Band 1',
						xtype : 'numberfield',
						hideTrigger : true,
						maxLength : 4,
						maxValue : 99,
						allowDecimals : false,
						minValue : 0,
						reference : 'txtWeekly5DayDurationBand1',
						name : 'weekly5DayDurationBand1'
					}, {
						fieldLabel : 'Weekly 5day Band 2',
						xtype : 'numberfield',
						hideTrigger : true,
						maxLength : 4,
						maxValue : 99,
						allowDecimals : false,
						minValue : 0,
						reference : 'txtWeekly5DayDurationBand2',
						name : 'weekly5DayDurationBand2'
					}, {
						fieldLabel : 'Weekly 6day Band',
						xtype : 'numberfield',
						hideTrigger : true,
						maxLength : 5,
						allowDecimals : false,
						minValue : 0,
						reference : 'txtWeekly6DayDuration',
						name : 'weekly6DayDuration'
					}, {
						fieldLabel : 'Weekly 7day Band',
						xtype : 'numberfield',
						hideTrigger : true,
						maxLength : 5,
						allowDecimals : false,
						minValue : 0,
						reference : 'txtWeekly7DayDuration',
						name : 'weekly7DayDuration'
					}, {
						fieldLabel : 'Weekly Day1 Start Time',
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 5,
						maxValue : 99,
						minValue : 0,
						reference : 'txtWeeklyDay1StartTime',
						name : 'weeklyDay1StartTime'
					}]
				}, {
					columnWidth : .25,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Penalty Dur'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbWeekly5Day1PenaltyDur',
						name : 'weekly5Day1PenaltyDur',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbWeekly5Day2PenaltyDur',
						name : 'weekly5Day2PenaltyDur',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbWeekly6DayPenaltyDur',
						name : 'weekly6DayPenaltyDur',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'duration',
						displayField : 'durationDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyDuration'
						},
						listConfig : {
							minWidth : 600
						},
						reference : 'cmbWeekly7DayPenaltyDur',
						name : 'weekly7DayPenaltyDur',
						listeners : {
								change : 'onPenaltyDurSelect'
								}
					}]
				}, {
					columnWidth : .17,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Payment'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						listeners : {
							change : 'onPaymentChange1'
						},
						reference : 'cmbWeekly5DayPaymentBand1',
						name : 'weekly5DayPaymentBand1'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						listeners : {
							change : 'onPaymentChange2'
						},
						reference : 'cmbWeekly5DayPaymentBand2',
						name : 'weekly5DayPaymentBand2'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						listeners : {
							change : 'onPaymentChange3'
						},
						reference : 'cmbWeekly6DayPayment',
						name : 'weekly6DayPayment'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						valueField : 'penalty',
						displayField : 'penaltyDesc',
						queryMode : 'local',
						store : {
							type : 'restViolationPenaltyPayment'
						},
						listConfig : {
							minWidth : 550
						},
						listeners : {
							change : 'onPaymentChange4'
						},
						reference : 'cmbWeekly7DayPayment',
						name : 'weekly7DayPayment'
					}]
				}, {
					columnWidth : .10,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Rest Period'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxWidth : 45,
						maxLength : 5,
						maxValue : 99,
						minValue : 0,
						reference : 'txtWeekly5Day1RestPeriod',
						name : 'weekly5Day1RestPeriod'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxWidth : 45,
						maxLength : 5,
						maxValue : 99,
						minValue : 0,
						reference : 'txtWeekly5Day2RestPeriod',
						name : 'weekly5Day2RestPeriod'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxWidth : 45,
						maxLength : 5,
						maxValue : 99,
						minValue : 0,
						reference : 'txtWeekly6DayRestPeriod',
						name : 'weekly6DayRestPeriod'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxWidth : 45,
						maxLength : 5,
						maxValue : 99,
						minValue : 0,
						reference : 'txtWeekly7DayRestPeriod',
						name : 'weekly7DayRestPeriod'
					}]
				},{
					columnWidth : .10,
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'displayfield',
						submitValue : false,
						fieldLabel : 'Flat Amt'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'weeklyflat1',
						reference : 'weeklyflat1'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'weeklyflat2',
						reference : 'weeklyflat2'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'weeklyflat3',
						reference : 'weeklyflat3'
					}, {
						xtype : 'customnumberfield',
						hideTrigger : true,
						maxLength : 7,
						maxValue : 9999.99,
						minValue : 0,
						disabled : true,
						name : 'weeklyflat4',
						reference : 'weeklyflat4'
					}]
				}]
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '0 5 0 10',
		items : [{
			xtype : 'displayfield',
			submitValue : false,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			submitValue : false,
			name : 'userId'
		}, {
			xtype : 'displayfield',
			submitValue : false,
			labelSeparator : '',
			margin : '0 0 0 0',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			submitValue : false,
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}
	// //////////////////////////////////////fieldset End
	]
});