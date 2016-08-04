/**
 * This is contract union Schedules form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'setup-contractunionscheduleform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	fieldDefaults :{
		labelSeparator : ''
	},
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
				fieldLabel : 'Contract Union Schedule Id',
				hidden : true,
				name : 'contractUnionScheduleId'
			},
			{
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* end hidden field */

			{
				xtype : 'container',
				anchor : '100%',
				layout : 'column',
				/*defaults : {
					maxWidth : 700
				},*/
				items : [ {
					columnWidth : .6,
					maxWidth : 700,
					xtype : 'fieldcontainer',
					layout : 'anchor',
					defaults : {
						anchor : '100%'
					},
					items : [ {
						xtype : 'container',
						margin : '0 0 5 0',
						layout : 'hbox',
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Schedule Code',
							width : '60%',
							maxWidth : 600,
							maxLength : 20,
							labelWidth : 180,
							allowBlank : false,
							name : 'scheduleCode'
						}, {
							xtype : 'combo',
							selectOnFocus : true,
							margin : '0 0 0 20',
							fieldLabel : 'Time Card Type',
							bind : {
								store : '{timeCardTypeList}'
							},
							valueField : 'timeCardTypeId',
							displayField : 'timeCardType',
							queryMode : 'local',
							forceSelection : true,
							allowBlank : false,
							//maxWidth : 200,
							width : '40%',
							name : 'timeCardTypeId',
							reference : 'timecardTypeCmb',
							listeners : {
								change : 'onTimeCardTypeComboSelect'
							}
						} ]

					},

					{
						xtype : 'customtextfield',
						fieldLabel : 'Schedule Name',
						width : '70%',
						maxWidth : 800,
						maxLength : 50,
						labelWidth : 180,
						allowBlank : false,
						name : 'scheduleName'
					}

					]
				}, {
					width : 180,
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
						labelWidth : 130,
						labelSeparator : '',
						fieldLabel : 'Disallow on Timecard'
					} ]

				}, {
					columnWidth : .4,
					xtype : 'container',
					layout : 'column',
					items : [ {
						// columnWidth:.25,
						width : 70,
						xtype : 'fieldcontainer',
						items : [ {
							xtype : 'displayfield',
							labelSeparator : '',
							cls : 'contractunionscheduleCls',
							fieldLabel : 'Hourly Pay'
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							margin : '0 20 0 20',
							name : 'isDisallowPayHourlyOnTimeCard'
						} ]
					}, {
						// columnWidth:.25,
						width : 70,
						xtype : 'fieldcontainer',
						items : [ {
							xtype : 'displayfield',
							labelSeparator : '',
							cls : 'contractunionscheduleCls',
							fieldLabel : 'Daily Pay'
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							margin : '0 20 0 20',
							name : 'isDisallowPayDailyOnTimeCard'
						} ]
					}, {
						// columnWidth:.25,
						width : 75,
						xtype : 'fieldcontainer',
						items : [ {
							xtype : 'displayfield',
							labelSeparator : '',
							cls : 'contractunionscheduleCls',
							fieldLabel : 'Weekly Pay'
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							margin : '0 20 0 20',
							name : 'isDisallowPayWeeklyOnTimeCard'
						} ]
					}, {
						columnWidth : 1.0,
						xtype : 'fieldcontainer',
						items : [ {
							xtype : 'displayfield',
							labelSeparator : '',
							cls : 'contractunionscheduleCls',
							labelWidth : 150,
							fieldLabel : 'Hourly Guarantees'
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							margin : '0 20 0 30',
							name : 'isDisallowPayHourlyGuaranteesOnTimeCard'
						} ]
					} ]
				} ]
			},
			{
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				maxWidth : 800,
				maxLength : 255,
				labelWidth : 180,
				width : '70%',
				name : 'description'
			},
			{
				xtype : 'container',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 350
				},
				items : [ {
					xtype : 'container',
					layout : 'hbox',
					width : '40%',
					maxWidth : 310,
					items : [ {
						xtype : 'checkbox',
						fieldLabel : 'Exempt Ind',
						inputValue : 1,
						uncheckedValue : 0,
						width : '70%',
						maxWidth : 200,
						labelWidth : 180,
						name : 'isExemptInd'
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '0 0 0 20',
						fieldLabel : 'Weekly OT',
						labelWidth : 70,
						maxWidth : 100,
						name : 'isWeeklyOT',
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
					name : 'isWaive2Of150'
				}, {
					xtype : 'checkbox',
					labelWidth : 165,
					fieldLabel : 'On Call Ind',
					margin : '0 0 0 10',
					maxWidth : 250,
					width : '20%',
					reference : 'cbOnCallInd',
					name : 'isOnCallInd',
					listeners : {
						change : 'onCallIndChange'
					}
				}, {
					xtype : 'checkbox',
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Venue High Time',
					reference : 'cbVenueHighTime',
					disabled : true,
					name : 'isVenueHighTime'
				} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 350
				},
				items : [ {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Hide Drive Time',
					width : '40%',
					maxWidth : 310,
					name : 'isHideDriveTime'
				}, {
					xtype : 'customnumberfield',
					// maxWidth : 300,
					maxWidth : 300,
					labelWidth : 200,
					fieldLabel : 'Premium Cap for Day 6',
					margin : '0 0 0 10',
					width : '30%',
					maxLength : 10,
					maxValue : 9999999,
					decimalPrecision : 2,
					name : 'premiumCapForDay6'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 165,
					fieldLabel : 'Pay Same As Non-Exempt',
					maxWidth : 250,
					width : '20%',
					margin : '0 0 0 10',
					bind : {
						disabled : '{!cbOnCallInd.checked}'
					},
					reference : 'cbPaySameAsNonExempt',
					name : 'isOnCallPaySameAsNonExempt'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Venue Rigging Time',
					reference : 'cbVenueRiggingTime',
					disabled : true,
					name : 'isVenueRiggingTime'
				} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 350
				},
				items : [ {
					xtype : 'numberfield',
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    mouseWheelEnabled : false,
				    allowDecimals : false,
				    allowBlank : false,
					fieldLabel : 'Guarantee Days',
					width : '40%',
					maxWidth : 310,
					maxValue : 9999,
					maxLength : 4,
					name : 'guaranteeDays'
				}, {
					xtype : 'customnumberfield',
					maxWidth : 300,
					labelWidth : 200,
					fieldLabel : 'Premium Cap for Day 7',
					width : '30%',
					margin : '0 0 0 10',
					maxLength : 10,
					maxValue : 9999999,
					decimalPrecision : 2,
					name : 'premiumCapForDay7'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 165,
					fieldLabel : 'Pay Gold OT Only',
					maxWidth : 250,
					width : '20%',
					margin : '0 0 0 10',
					bind : {
						disabled : '{!cbOnCallInd.checked}'
					},
					reference : 'cbPayGoldOTOnly',
					name : 'isPayGoldOTOnly'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Venue Const Time',
					reference : 'cbVenueConstTime',
					disabled : true,
					name : 'isVenueConstTime'
				} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 350
				},
				items : [ {
					xtype : 'customnumberfield',
					fieldLabel : 'Guarantee Hrs',
					width : '40%',
					maxWidth : 310,
					maxLength : 7,
					maxValue : 9999,
					decimalPrecision : 2,
					reference : 'nfGuaranteeHrs',
					name : 'guaranteeHours'
				}, {
					xtype : 'customnumberfield',
					maxWidth : 300,
					labelWidth : 200,
					fieldLabel : 'Weekly Cap',
					width : '30%',
					margin : '0 0 0 10',
					maxLength : 14,
					maxValue : 9999999,
					decimalPrecision : 6,
					name : 'weeklyCap'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 165,
					fieldLabel : 'Pay MP',
					maxWidth : 250,
					margin : '0 0 0 10',
					width : '20%',
					bind : {
						disabled : '{!cbOnCallInd.checked}'
					},
					reference : 'cbPayMP',
					name : 'isOnCallPayMealPenalty'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Venue Loading Time',
					reference : 'cbVenueLoadingTime',
					disabled : true,
					name : 'isVenueLoadingTime'
				} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 250
				},
				items : [ {
					xtype : 'numberfield',
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    mouseWheelEnabled : false,
				    allowDecimals : false,
					fieldLabel : 'Distant Gty Days',
					width : '40%',
					maxLength : 4,
					maxValue : 9999,
					maxWidth : 310,
					name : 'distantGuaranteeDays'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 300,
					labelWidth : 200,
					fieldLabel : 'Use Scale OT Rate',
					width : '30%',
					margin : '0 0 0 10',
					name : 'isUseScaleOTRate'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 165,
					fieldLabel : 'Pay NP',
					width : '20%',
					margin : '0 0 0 10',
					bind : {
						disabled : '{!cbOnCallInd.checked}'
					},
					reference : 'cbPayNP',
					name : 'isOnCallPayNP'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Venue Maint Costcode Time',
					reference : 'cbVenueMaintCostcodeTime',
					disabled : true,
					name : 'isVenueMaintCostCodeTime'
				} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 250
				},
				items : [
						{
							xtype : 'customnumberfield',
							fieldLabel : 'Distant Gty Hrs',
							width : '35%',
							maxWidth : 310,
							maxLength : 9,
							maxValue : 9999999,
							name : 'distantGuaranteeHours'
						},
						{
							xtype : 'customnumberfield',
							// maxWidth : 300,
							maxWidth : 300,
							labelWidth : 200,
							fieldLabel : 'Max mult when OT cap reached',
							width : '30%',
							margin : '0 0 0 10',
							decimalPrecision : 2,
							maxLength : 5,
							maxValue : 99,
							name : 'maximumMultiplierWhenOTCapReached'
						},
						{
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							labelWidth : 165,
							fieldLabel : 'Pay RV',
							width : '20%',
							margin : '0 0 0 10',
							bind : {
								disabled : '{!cbOnCallInd.checked}'
							},
							reference : 'cbPayRV',
							name : 'isOnCallPayRV'
						},
						{
							xtype : 'customtextfield',
							maxWidth : 300,
							width : '21%',
							fieldLabel : 'Venue Maint Costcode Value',
							reference : 'venueMaintCostcodeValue',
							disabled : true,
							maxLength : 15,
							name : 'venueMaintCostCodeValue'
						} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 250
				},
				items : [ {
					xtype : 'customnumberfield',
					fieldLabel : 'Basic Hourly Rate Cap',
					width : '40%',
					maxWidth : 310,
					decimalPrecision : 6,
					maxLength : 14,
					maxValue : 9999999,			
					name : 'maximumBasicHourlyRate'
				}, {
					xtype : 'customnumberfield',
					maxWidth : 300,
					maxLength : 7,
					maxValue : 99,
					labelWidth : 200,
					margin : '0 0 0 10',
					fieldLabel : 'Gold Time Unpaid Gap',
					width : '30%',
					decimalPrecision : 2,
					name : 'goldTimeUnPaidGap'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 165,
					margin : '0 0 0 10',
					fieldLabel : 'Pay LD',
					width : '20%',
					bind : {
						disabled : '{!cbOnCallInd.checked}'
					},
					reference : 'cbPayLD',
					name : 'isOnCallPayLD'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Venue JobTitle Day Split',
					reference : 'cbVenueJobTitleDaySplit',
					disabled : true,
					name : 'isVenueJobTitleDaySplit'
				} ]
			},
			{
				xtype : 'container',
				margin : '0 0 5 0',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 250
				},
				items : [ {
					xtype : 'customnumberfield',
					fieldLabel : 'Hourly Overtime Rate Cap',
					maxLength : 14,
					maxValue : 9999999,
					decimalPrecision : 6,
					width : '40%',
					maxWidth : 310,
					name : 'hourlyOTRateCap'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 300,
					labelWidth : 200,
					margin : '0 0 0 10',
					fieldLabel : 'Pay Prod Fee',
					width : '30%',
					name : 'isPayProdFee'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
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
				xtype : 'container',
				margin : '0 0 5 0',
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
							maxWidth : 320
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							labelWidth : 200,
							fieldLabel : 'Pay Short Wk Studio',
							width : '20%',
							name : 'isPayShortWeekStudio'
						},
						{
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							labelWidth : 165,
							width : '20%',
							margin : '0 0 0 10',
							fieldLabel : 'Show Daily Rate',
							width : '20%',
							name : 'isShowDailyRate'
						}]
			}, {
				xtype : 'container',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					maxWidth : 250
				},
				items : [ {
					xtype : 'customnumberfield',
					fieldLabel : 'Gold Time Paid Gap',
					maxLength : 7,
					maxValue : 99,
					width : '40%',
					maxWidth : 310,
					decimalPrecision : 2,
					name : 'goldTimePaidGap'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 300,
					labelWidth : 200,
					margin : '0 0 0 10',
					fieldLabel : 'Hide Guarantee Hrs',
					width : '30%',
					reference : 'cbHideGuaranteeHrs',
					name : 'isHideGuaranteeHours'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 165,
					fieldLabel : 'Pay At Scale Rate',
					width : '20%',
					margin : '0 0 0 10',
					name : 'isPayAtScaleRate'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'One idle day breaks week',
					name : 'isOneIdleDayBreaksWeek'
				} ]
			}, {
				xtype : 'container',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 250
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Pay 2nd Meal',
					width : '40%',
					maxWidth : 310,
					name : 'isPaySecondMeal'
				}, {
					xtype : 'checkbox',
					maxWidth : 300,
					labelWidth : 200,
					margin : '0 0 0 10',
					fieldLabel : 'Auto Apply Wrap Grace',
					width : '30%',
					name : 'isAutoApplyWrapGrace'
				}, {
					xtype : 'checkbox',
					labelWidth : 165,
					fieldLabel : 'Display MP Msg',
					width : '20%',
					margin : '0 0 0 10',
					name : 'isDisplayMPMessage'
				}, {
					xtype : 'checkbox',
					// maxWidth : 300,
					width : '20%',
					fieldLabel : 'Stay On Day7 Until Break',
					name : 'isStayOnDay7UntilBreak'
				} ]
			}, {
				xtype : 'container',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					labelWidth : 180,
					inputValue : 1,
					uncheckedValue : 0,
					maxWidth : 250
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Pay Wkly Unworked Hrs At 1x',
					width : '40%',
					maxWidth : 310,
					name : 'isPayWeeklyUnWorkedHoursAt1x'
				}, {
					xtype : 'checkbox',
					maxWidth : 300,
					labelWidth : 200,
					margin : '0 0 0 10',
					fieldLabel : 'Suppress Dly Guar For Wkly',
					width : '30%',
					name : 'isSupressDailyGuaranteeForWeekly'
				}, {
					xtype : 'checkbox',
					// maxWidth : 300,
					labelWidth : 165,
					fieldLabel : 'Suppress MP Waived Msg',
					width : '20%',
					margin : '0 0 0 10',
					name : 'isSuppressMPWaivedMessage'
				}, {
					xtype : 'checkbox',
					// maxWidth:250,
					width : '20%',
					fieldLabel : 'Set 2x After 8hrs 1.5x',
					name : 'isSet200After8Hours150x'
				} ]
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					labelWidth : 180,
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
});