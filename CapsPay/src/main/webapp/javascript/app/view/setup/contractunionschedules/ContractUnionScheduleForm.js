/**
 * This is contract union Schedules form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionschedules.ContractUnionScheduleForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm',
							'CapsPay.view.common.CustomCombo' ],
					xtype : 'setup-contractunionscheduleform',
					isDuplicateBtn : false,
					autoScroll : true,
					bodyPadding : 10,
					defaults : {
						xtype : 'customtextfield',
						layout : 'anchor'// ,
					// labelWidth : 150
					},
					items : [
							/*
							 * hidden field is used to save/update/delete the
							 * form
							 */
							{
								fieldLabel : '',
								hidden : true,
								name : 'id'
							},
							{
								fieldLabel : 'UpdateCount',
								hidden : true,
								name : 'updateCount'
							},
							/* end hidden field */

							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'column',
								defaults : {
									maxWidth : 700
								},
								items : [ {
									columnWidth : .6,
									xtype : 'fieldcontainer',
									layout : 'anchor',
									defaults : {
										anchor : '100%'
									},
									items : [ {
										xtype : 'fieldcontainer',
										layout : 'hbox',
										items : [ {
											xtype : 'customtextfield',
											fieldLabel : 'Schedule Code',
											width : '60%',
											maxWidth : 600,
											labelWidth : 180,
											allowBlank : false,
											name : 'scheduleCode'
										}, {
											xtype : 'combo',
											margin : '0 0 0 20',
											fieldLabel : 'Time Card Type',
											bind : {
												store : '{timeCardTypeList}'
											},
											valueField : 'timeCardType',
											displayField : 'timeCardType',
											queryMode : 'local',
											forceSelection : true,
											allowBlank : false,
											maxWidth : 200,
											width : '40%',
											name : 'timeCardType'
										} ]

									},

									{
										xtype : 'customtextfield',
										fieldLabel : 'Schedule Name',
										maxWidth : 800,
										labelWidth : 180,
										allowBlank : false,
										name : 'scheduleName'
									}

									]
								}, {
									width : 200,
									xtype : 'fieldcontainer',
									defaults : {
										margin : '0 20 0 20'
									},
									items : [ {
										xtype : 'displayfield',
										style : 'visibility:hidden',
										fieldLabel : 'blank'
									}, {
										xtype : 'displayfield',
										labelWidth : 180,
										labelSeparator : '',
										fieldLabel : 'Disallow on Timecard'
									} ]

								}, {
									columnWidth : .4,
									xtype : 'fieldcontainer',
									layout : 'column',
									items : [ {
										// columnWidth:.25,
										width : 70,
										xtype : 'fieldcontainer',
										items : [ {
											xtype : 'displayfield',
											labelSeparator : '',
											fieldLabel : 'Hourly Pay'
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											margin : '0 20 0 20',
											name : 'allowHourlyPay'
										} ]
									}, {
										// columnWidth:.25,
										width : 70,
										xtype : 'fieldcontainer',
										items : [ {
											xtype : 'displayfield',
											labelSeparator : '',
											fieldLabel : 'Daily Pay'
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											margin : '0 20 0 20',
											name : 'allowDailyPay'
										} ]
									}, {
										// columnWidth:.25,
										width : 75,
										xtype : 'fieldcontainer',
										items : [ {
											xtype : 'displayfield',
											labelSeparator : '',
											fieldLabel : 'Weekly Pay'
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											margin : '0 20 0 20',
											name : 'allowWeeklyPay'
										} ]
									}, {
										columnWidth : 1.0,
										xtype : 'fieldcontainer',
										items : [ {
											xtype : 'displayfield',
											labelSeparator : '',
											labelWidth : 150,
											fieldLabel : 'Hourly Guarantees'
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											margin : '0 20 0 30',
											name : 'allowHourlyGuarantees'
										} ]
									} ]
								} ]
							},
							{
								xtype : 'customtextarea',
								fieldLabel : 'Description',
								maxWidth : 800,
								labelWidth : 180,
								width : '70%',
								name : 'description'
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 350
								},
								items : [ {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									width : '40%',
									maxWidth : 310,
									items : [ {
										xtype : 'checkbox',
										fieldLabel : 'Exempt Ind',
										width : '70%',
										maxWidth : 200,
										labelWidth : 180,
										name : 'exemptInd'
									}, {
										xtype : 'checkbox',
										margin : '0 0 0 20',
										fieldLabel : 'Weekly OT',
										labelWidth : 70,
										maxWidth : 100,
										width : '30%'
									} ]
								},

								{
									xtype : 'checkbox',
									// maxWidth : 300,
									fieldLabel : 'Waive any 2 of 1.5X OT',
									maxWidth : 300,
									labelWidth : 200,
									margin : '0 0 0 10',
									width : '30%',
									name : 'waiveAny2ofOneAndHalfTimesOT'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'On Call Ind',
									margin : '0 0 0 10',
									maxWidth : 250,
									width : '20%',
									name : 'onCallInd'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Venue High Time',
									name : 'venueHighTime'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 350
								},
								items : [ {
									xtype : 'checkbox',
									fieldLabel : 'Hide Drive Time',
									width : '40%',
									maxWidth : 310,
									name : 'hideDriveTime'
								}, {
									xtype : 'customtextfield',
									// maxWidth : 300,
									maxWidth : 300,
									labelWidth : 200,
									fieldLabel : 'Premium Cap for Day 6',
									margin : '0 0 0 10',
									width : '30%',
									name : 'premiumCapforDay6'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'Pay Same As Non-Exempt',
									maxWidth : 250,
									width : '20%',
									margin : '0 0 0 10',
									name : 'paySameAsNonExempt'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Venue Rigging Time',
									name : 'venueRiggingTime'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 350
								},
								items : [ {
									xtype : 'customtextfield',
									fieldLabel : 'Guarantee Days',
									width : '40%',
									maxWidth : 310,
									name : 'guaranteeDays'
								}, {
									xtype : 'customtextfield',
									maxWidth : 300,
									labelWidth : 200,
									fieldLabel : 'Premium Cap for Day 7',
									width : '30%',
									margin : '0 0 0 10',
									name : 'premiumCapforDay7'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'Pay Gold OT Only',
									maxWidth : 250,
									width : '20%',
									margin : '0 0 0 10',
									name : 'payGoldOTOnly'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Venue Const Time',
									name : 'venueConstTime'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 350
								},
								items : [ {
									xtype : 'checkbox',
									fieldLabel : 'Guarantee Hrs',
									width : '40%',
									maxWidth : 310,
									name : 'guaranteeHrs'
								}, {
									xtype : 'customtextfield',
									maxWidth : 300,
									labelWidth : 200,
									fieldLabel : 'Weekly Cap',
									width : '30%',
									margin : '0 0 0 10',
									name : 'weeklyCap'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'Pay MP',
									maxWidth : 250,
									margin : '0 0 0 10',
									width : '20%',
									name : 'payMP'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Venue Loading Time',
									name : 'venueLoadingTime'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [ {
									xtype : 'customtextfield',
									fieldLabel : 'Distant Gty Days',
									width : '40%',
									maxWidth : 310,
									name : 'distantGtyDays'
								}, {
									xtype : 'checkbox',
									maxWidth : 300,
									labelWidth : 200,
									fieldLabel : 'Use Scale OT Rate',
									width : '30%',
									margin : '0 0 0 10',
									name : 'useScaleOTRate'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'Pay NP',
									width : '20%',
									margin : '0 0 0 10',
									name : 'payNP'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Venue Maint Costcode Time',
									name : 'venueMaintCostcodeTime'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [
										{
											xtype : 'customtextfield',
											fieldLabel : 'Distant Gty Hrs',
											width : '35%',
											maxWidth : 310,
											name : 'distantGtyHrs'
										},
										{
											xtype : 'customtextfield',
											// maxWidth : 300,
											maxWidth : 300,
											labelWidth : 200,
											fieldLabel : 'Max mult when OT cap reached',
											width : '30%',
											margin : '0 0 0 10',
											name : 'maxmultwhenOTcapreached'
										},
										{
											xtype : 'checkbox',
											labelWidth : 165,
											fieldLabel : 'Pay RV',
											width : '20%',
											margin : '0 0 0 10',
											name : 'payRV'
										},
										{
											xtype : 'customtextfield',
											maxWidth : 300,
											width : '21%',
											fieldLabel : 'Venue Maint Costcode Value',
											name : 'venueMaintCostcodeValue'
										} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [ {
									xtype : 'customtextfield',
									fieldLabel : 'Basic Hourly Rate Cap',
									width : '40%',
									maxWidth : 310,
									name : 'basicHourlyRateCap'
								}, {
									xtype : 'customtextfield',
									maxWidth : 300,
									labelWidth : 200,
									margin : '0 0 0 10',
									fieldLabel : 'Gold Time Unpaid Gap',
									width : '30%',
									name : 'goldTimeUnpaidGap'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									margin : '0 0 0 10',
									fieldLabel : 'Pay LD',
									width : '20%',
									name : 'payLD'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Venue JobTitle Day Split',
									name : 'venueJobTitleDaySplit'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [ {
									xtype : 'customtextfield',
									fieldLabel : 'Hourly Overtime Rate Cap',
									width : '40%',
									maxWidth : 310,
									name : 'hourlyOvertimeRateCap'
								}, {
									xtype : 'checkbox',
									maxWidth : 300,
									labelWidth : 200,
									margin : '0 0 0 10',
									fieldLabel : 'Pay Prod Fee',
									width : '30%',
									name : 'payProdFee'
								}, {
									xtype : 'combo',
									labelWidth : 165,
									fieldLabel : 'Sum To Total',
									bind : {
										store : '{sumTotalList}'
									},
									valueField : 'sumTotal',
									margin : '0 0 0 10',
									displayField : 'sumTotalDescription',
									queryMode : 'local',
									width : '25%',
									name : 'sumToTotal'
								} ]
							},
							{
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 300
								},
								items : [
										{
											xtype : 'label',
											text : '(Scale Rate mult. when 5 or less, else actual Rate Cap)',
											width : '40%',
											maxWidth : 340
										}, {
											xtype : 'checkbox',
											// maxWidth : 300,
											fieldLabel : 'Pay Short Wk Studio',
											width : '20%',
											name : 'payShortWkStudio'
										} ]
							}, {
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [ {
									xtype : 'customtextfield',
									fieldLabel : 'Gold Time Paid Gap',
									width : '40%',
									maxWidth : 310,
									name : 'goldTimePaidGap'
								}, {
									xtype : 'checkbox',
									maxWidth : 300,
									labelWidth : 200,
									margin : '0 0 0 10',
									fieldLabel : 'Hide Guarantee Hrs',
									width : '30%',
									name : 'hideGuaranteeHrs'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'Pay At Scale Rate',
									width : '20%',
									margin : '0 0 0 10',
									name : 'payAtScaleRate'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'One idle day breaks week',
									name : 'oneidledaybreaksweek'
								} ]
							}, {
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [ {
									xtype : 'checkbox',
									fieldLabel : 'Pay 2nd Meal',
									width : '40%',
									maxWidth : 310,
									name : 'pay2ndMeal'
								}, {
									xtype : 'customtextfield',
									maxWidth : 300,
									labelWidth : 200,
									margin : '0 0 0 10',
									fieldLabel : 'Auto Apply Wrap Grace',
									width : '30%',
									name : 'autoApplyWrapGrace'
								}, {
									xtype : 'checkbox',
									labelWidth : 165,
									fieldLabel : 'Display MP Msg',
									width : '20%',
									margin : '0 0 0 10',
									name : 'displayMPMsg'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									width : '20%',
									fieldLabel : 'Stay On Day7 Until Break',
									name : 'stayOnDay7UntilBreak'
								} ]
							}, {
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'hbox',
								defaults : {
									labelWidth : 180,
									maxWidth : 250
								},
								items : [ {
									xtype : 'checkbox',
									fieldLabel : 'Pay Wkly Unworked Hrs At 1x',
									width : '40%',
									maxWidth : 310,
									name : 'payWklyUnworkedHrsAt1x'
								}, {
									xtype : 'checkbox',
									maxWidth : 300,
									labelWidth : 200,
									margin : '0 0 0 10',
									fieldLabel : 'Suppress Dly Guar For Wkly',
									width : '30%',
									name : 'suppressDlyGuarForWkly'
								}, {
									xtype : 'checkbox',
									// maxWidth : 300,
									labelWidth : 165,
									fieldLabel : 'Suppress MP Waived Msg',
									width : '20%',
									margin : '0 0 0 10',
									name : 'suppressMPWaivedMsg'
								}, {
									xtype : 'checkbox',
									// maxWidth:250,
									width : '20%',
									fieldLabel : 'Set 2x After 8hrs 1.5x',
									name : 'set2xAfter8hrs15x'
								} ]
							}, {
								xtype : 'container',
								layout : 'hbox',
								padding : '5 5 0 0',
								// anchor : '80%',
								items : [ {
									xtype : 'displayfield',
									fieldLabel : 'Last updated By'
								}, {
									xtype : 'tbspacer',
									width : 5
								}, {
									xtype : 'displayfield',
									name : 'updateUser'
								}, {
									xtype : 'tbspacer',
									width : 50
								}, {
									xtype : 'label',
									text : ' @ '
								}, {
									xtype : 'tbspacer',
									width : 5
								}, {
									xtype : 'displayfield',
									fieldLabel : '',
									name : 'updateDatetime'
								} ]
							} ]
				});