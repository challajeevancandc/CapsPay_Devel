/**
 * Admin's rules - Rest Violation Rules form
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'rules-restviolationrulesform',
					bodyPadding : '5 10 5 10',
					isDuplicateBtn : true,
					autoScroll : true,
					defaults : {
						xtype : 'customtextfield'//,
						//layout : 'anchor'// ,
					// labelWidth : 150
					},
					fieldDefaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [
					{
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
//							layout : 'column',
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
											reference : 'ruleNameField',
											allowBlank : false,
											name : 'ruleName' 
						        	 },{
						        		 xtype : 'checkbox',
						        		 margin : '0 0 0 20',
						        		 labelWidth :60,
										 fieldLabel : 'Is Active',
										 reference : 'isActive',
										 inputValue : 1,
										 uncheckedValue  : 0,
										 name : 'isActive'
						        	 }]
						         },
						         {
							xtype : 'customtextarea',
							fieldLabel : 'Description',
							grow      : true,
							height : 40,
							width : '100%',
							maxWidth : 600,
							allowBlank : false,
							name : 'description'
						} ]
						}]
					},
					{
						xtype : 'fieldset',
						style : 'padding-top : 5px;',
						//bodyStyle : 'margin-top : 2px;',
						width : 900,
						layout : {
							type : 'vbox',
							align : 'stretch'
						},
						items :[{
							xtype : 'form',
							reference : 'restViolationRuleDetailForm',
							border : false,
							autoHeight : true,
//							layout : 'column',
							items : [{
								xtype : 'hiddenfield',
								name : 'restViolationRuleDetailId'
					         },
					         {
									xtype : 'hiddenfield',
									name : 'restViolationRuleId'
						    },{
							xtype : 'fieldcontainer',
							margin :'2 0 0 0',
							layout : 'column',
							items : [{
								columnWidth : .30,
								xtype : 'container',
								//margin : '0 0 0 10',
								layout : {
									type : 'vbox',
									align : 'stretch'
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
							},{
								columnWidth : .30,
								xtype : 'container',
								margin : '0 0 0 10',
								layout : {
									type : 'vbox',
									align : 'stretch'
								},
								items : [ {
									xtype : 'combo',
									selectOnFocus : true,
					    			valueField : 'effectiveDate',
					    			displayField : 'effectiveDate',
					    			queryMode : 'local',
					    			bind : {
					    				store  : '{restViolationRuleEffectiveDateComboList}'
					    			},
					    			submitValue : false,
					    			maxWidth : 250,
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
									// anchor : '35%',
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
									forceSelection : true,
									bind : {
										store : '{rvMultiplierCapList}'
									},
									// listConfig : {
									// minWidth : 200
									// },
									name : 'rvMultiplierCap'
								}]
							},{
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
									items : [ {
										columnWidth : .25,
										xtype : 'container',
										maxWidth : 70,
										// margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'displayfield',
											//margin : '0 0 2 0',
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
										}

										]
									}, {
										columnWidth : .35,
										xtype : 'container',
										maxWidth : 75,
										margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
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
											minValue :  0,
											name : 'amAdjustmentHours'
										}, {
											xtype : 'customnumberfield',
											hideTrigger : true,
											maxLength : 6,
											minValue :  0,
											name : 'pmAdjustmentHours'
										}

										]
									}

									]
								}]
							}]
						},{
							xtype : 'fieldcontainer',
							layout : 'column',
							items : [{
								columnWidth : .30,
								xtype : 'container',
								//margin : '0 0 0 10',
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
							},{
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
									// anchor : '35%',
									// maxWidth : 250,
									inputValue : 1,
									uncheckedValue : 0,
									reference : 'portalToPortalCheckBox',
									name : 'portalToPortal'
								}]
							},{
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
									labelWidth : 140,
									inputValue : 1,
									uncheckedValue : 0,
									name : 'isMultiBand'
								}]
							}]
						},{
							xtype : 'fieldcontainer',
							layout : 'column',
							items : [{
								columnWidth : .30,
								xtype : 'container',
								//margin : '0 0 0 10',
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
									maxValue: 99,
									maxLength : 5,
									minValue : 0,
									reference : 'dailyBand1',
									name : 'band1Daily'
								}, {
									xtype : 'customnumberfield',
									fieldLabel : 'Daily Band 2',
									hideTrigger : true,
									maxValue: 99,
									maxLength : 5,
									minValue : 0,
									reference : 'dailyBand2',
									name : 'band2Daily'
								}, {
									xtype : 'customnumberfield',
									fieldLabel : 'Daily Band 3',
									hideTrigger : true,
									maxValue: 99,
									maxLength : 5,
									minValue : 0,
									reference : 'dailyBand3',
									name : 'band3Daily'
								}]
							},{
								columnWidth : .30,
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
									forceSelection : true,
									bind : {
										store : '{restViolationDurationList}'
									},
									listConfig : {
										minWidth : 600
									},
									reference : 'cmbRule1DurationDaily',
									name : 'rule1DurationDaily'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									valueField : 'duration',
									displayField : 'durationDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationDurationList}'
									},
									listConfig : {
										minWidth : 600
									},
									reference : 'cmbRule2DurationDaily',
									name : 'rule2DurationDaily'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									valueField : 'duration',
									displayField : 'durationDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationDurationList}'
									},
									listConfig : {
										minWidth : 600
									},
									reference : 'cmbRule3DurationDaily',
									name : 'rule3DurationDaily'
								}]
							},{
								columnWidth : .30,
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
									//margin : '5 0 0 0',
									selectOnFocus : true,
									maxWidth : 250,
									valueField : 'penalty',
									displayField : 'penaltyDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbRule1PaymentDaily',
									name : 'rule1PaymentDaily'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									maxWidth : 250,
									valueField : 'penalty',
									displayField : 'penaltyDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbRule2PaymentDaily',
									name : 'rule2PaymentDaily'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									maxWidth : 250,
									valueField : 'penalty',
									displayField : 'penaltyDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbRule3PaymentDaily',
									name : 'rule3PaymentDaily'
								}]
							}]
						},{
							xtype : 'fieldcontainer',
							layout : 'column',
							items : [{
								columnWidth : .30,
								xtype : 'container',
								//margin : '0 0 0 10',
								layout : {
									type : 'vbox',
									align : 'stretch'
								},
								defaults :{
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
							},{
								columnWidth : .30,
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
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbWeekly5DayPaymentBand1',
									name : 'weekly5DayPaymentBand1'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									valueField : 'penalty',
									displayField : 'penaltyDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbWeekly5DayPaymentBand2',
									name : 'weekly5DayPaymentBand2'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									valueField : 'penalty',
									displayField : 'penaltyDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbWeekly6DayPayment',
									name : 'weekly6DayPayment'
								}, {
									xtype : 'combo',
									selectOnFocus : true,
									valueField : 'penalty',
									displayField : 'penaltyDesc',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{restViolationPenaltyList}'
									},
									listConfig : {
										minWidth : 550
									},
									reference : 'cmbWeekly7DayPayment',
									name : 'weekly7DayPayment'
								}]
							},{
								columnWidth : .30,
								xtype : 'container',
								margin : '0 0 0 10',
								layout : {
									type : 'vbox',
									align : 'stretch'
								},
								items : [{
									xtype : 'displayfield',
									submitValue : false,
									fieldLabel : 'Length'
								}, {
									xtype : 'customnumberfield',
									hideTrigger : true,
									maxWidth : 45,
									maxLength : 5,
									maxValue : 99,
									minValue : 0,
									reference : 'txtWeekly5DayWeekendLengthBand1',
									name : 'weekly5DayWeekendLengthBand1'
								}, {
									xtype : 'customnumberfield',
									hideTrigger : true,
									maxWidth : 45,
									maxLength : 5,
									maxValue : 99,
									minValue : 0,
									reference : 'txtWeekly5DayWeekendLengthBand2',
									name : 'weekly5DayWeekendLenthBand2'
								}, {
									xtype : 'customnumberfield',
									hideTrigger : true,
									maxWidth : 45,
									maxLength : 5,
									maxValue : 99,
									minValue : 0,
									reference : 'txtWeekly6DayWeekendLength',
									name : 'weekly6DayWeekendLength'
								}, {
									xtype : 'customnumberfield',
									hideTrigger : true,
									maxWidth : 45,
									maxLength : 5,
									maxValue : 99,
									minValue : 0,
									reference : 'txtWeekly7DayWeekendLength',
									name : 'weekly7DayWeekendLength'
								}]
							}]
						}]
					}]
					},
					
					
					
			/////////////////kamal////////////////////////////		
					
					
/*					
					{
						xtype : 'fieldset',
						width : 900,
						//hidden : true,
						//border : '1 0 0 0',
						style : 'padding-top : 5px;',
						
						 * bodyStyle : { paddingTop : 10 },
						 
						layout : 'column',
						items : [ {
							columnWidth : .30,
							xtype : 'container',
							maxWidth : 260,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							defaults : {
								maxWidth : 230
							},
							items : [ {
								xtype : 'datefield',
								maxWidth : 260,
								fieldLabel : 'Effective Date',
								format : Helper.getDefaultDateFormat(),
								name : 'effectiveDate'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								fieldLabel : 'Interval',
								name : 'interval'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Allow Overrides',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'allowOverrides'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Calc On Elapsed',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'calcOnElapsed'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'blank',
								labelStyle : 'visibility : hidden;',
								value : 'Period Hrs'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Daily Band 1',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Daily Band 2',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Daily Band 3',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Duration',
								style : 'visibility : hidden',
								value : 'Duration'
							}, {
								fieldLabel : 'Weekly 5day Band 1',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly 5day Band 2',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly 6day Band',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly 7day Band',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly Day1 Start Time',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							} ]
						}, {
							columnWidth : .30,
							xtype : 'container',
							margin : '0 0 0 20',
							maxWidth : 250,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							defaults : {
								maxWidth : 250
							},
							items : [ {
								xtype : 'combo',
								selectOnFocus : true,
								maxWidth : 250,
								fieldLabel : 'blank',
								labelStyle : 'visibility:hidden',
								labelWidth : 110
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								fieldLabel : 'RV Cap',
								labelWidth : 110,
								// anchor : '35%',
								maxWidth : 250,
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
								forceSelection : true,
								bind : {
									store : '{rvMultiplierCapList}'
								},
								// listConfig : {
								// minWidth : 200
								// },
								name : 'rvMultiplierCap'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Portal to Portal',
								labelWidth : 110,
								// anchor : '35%',
								// maxWidth : 250,
								inputValue : 1,
								uncheckedValue : 0,
								name : 'portalToPortal'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Penalty Dur'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'duration',
								displayField : 'durationDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationDurationList}'
								},
								listConfig : {
									minWidth : 600
								},
								name : 'duration'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'duration',
								displayField : 'durationDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationDurationList}'
								},
								listConfig : {
									minWidth : 600
								},
								name : 'duration'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'duration',
								displayField : 'durationDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationDurationList}'
								},
								listConfig : {
									minWidth : 600
								},
								name : 'duration'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Payment'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							} ]
						}, {
							columnWidth : .30,
							xtype : 'container',
							maxWidth : 250,
							margin : '0 0 0 20',
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [ {
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'vbox',
								// margin : '0 0 0 5',

								items : [ {
									xtype : 'container',
									layout : 'column',
									items : [ {
										columnWidth : .15,
										xtype : 'container',
										maxWidth : 70,
										// margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'label',
											margin : '0 0 2 0',
											text : 'Incl Travel'
										}, {
											xtype : 'checkbox',
											fieldLabel : 'AM',
											labelWidth : 20,
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}, {
											xtype : 'checkbox',
											fieldLabel : 'PM',
											labelWidth : 20,
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}

										]
									}, {
										columnWidth : .15,
										xtype : 'container',
										maxWidth : 80,
										margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'label',
											margin : '0 0 2 0',
											text : 'Incl Makeup'
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}

										]
									}, {
										columnWidth : .15,
										xtype : 'container',
										maxWidth : 70,
										margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'label',
											margin : '0 0 2 0',
											text : 'Adj Hrs'
										}, {
											xtype : 'numberfield',
											hideTrigger : true,
											maxLength : 9,
											name : ''
										}, {
											xtype : 'numberfield',
											hideTrigger : true,
											maxLength : 9,
											name : ''
										}

										]
									}

									]
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Commercial Multi-Band',
									labelWidth : 140,
									name : ''
								} ]

							},

							{
								margin : '10 0 0 0',
								xtype : 'displayfield',
								fieldLabel : 'Penalty Pymt'
							}, {
								xtype : 'combo',
								//margin : '5 0 0 0',
								selectOnFocus : true,
								maxWidth : 250,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								maxWidth : 250,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								maxWidth : 250,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Length'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							} ]
						} ]
					},*/
					
					{
						xtype : 'container',
						layout : 'hbox',
						padding : '0 5 0 10',
						items : [ {
							xtype : 'displayfield',
							submitValue : false,
							// labelWidth : 110,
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
						} ]
					}
					// //////////////////////////////////////fieldset End
					
					]
				});