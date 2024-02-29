Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	// extend:'Ext.form.Panel',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-otrulesform',
	bodyPadding : '5 5 5 5',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [{
		xtype : 'fieldset',
		border : false,
		layout : {
			type : 'column'
		},
		items : [{
			columnWidth : .5,
			xtype : 'form',
			border : false,
			reference : 'otRuleDetail',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [
			// hidden field used to save the form
			{
				xtype : 'customtextfield',
				fieldLabel : 'OTRuleId',
				labelWidth : 110,
				maxLength : 45,
				hidden : true,
				name : 'otRuleId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Update Count',
				labelWidth : 110,
				maxLength : 45,
				hidden : true,
				name : 'updateCount'
			},
			// eof hidden field
			{
				xtype : 'customtextfield',
				fieldLabel : 'Rule Name',
				labelWidth : 110,
				allowBlank : false,
				maxLength : 45,
				reference : 'ruleNameField',
				name : 'ruleName'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				labelWidth : 110,
				allowBlank : false,
				maxLength : 255,
				name : 'description'
			}]

		}, {
			columnWidth : .5,
			xtype : 'container',
			margin : '0 0 0 20',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Active',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'isActive',
				name : 'isActive'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Generic Rule',
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'isStandardRule',
				name : 'isStandardRule'
			}]
		}]
	},

	// ///////////////////////////Ot Rule header /////////////////////////////////////////////
	{
		xtype : 'fieldset',
		style : 'padding-top : 5px;',
		items : [{
			xtype : 'form',
			reference : 'otRuleHeaderForm',
			border : false,
			autoHeight : true,
			layout : 'column',
			items : [{
				xtype : 'hiddenfield',
				name : 'otRuleHeaderId'
			}, {
				columnWidth : .20,
				maxWidth : 210,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 110
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
					format : Helper.getDefaultDateFormat(),
					allowBlank : false,
					reference : 'effectiveDate',
					name : 'effectiveDate'
				}, {
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 6,
					maxValue : 999,
					labelSeparator : '',
					labelWidth : 150,
					fieldLabel : ' Default Grid &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp 100',
					reference : 'default100xField',
					name : 'default100x'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Rule Calc Method',
					labelWidth : 110,
					valueField : 'ruleCalcMethod',
					displayField : 'ruleCalcMethod',
					queryMode : 'local',
					allowBlank : false,
					forceSelection : true,
					// listConfig : {
					// minWidth : 200
					// },
					bind : {
						store : '{ruleCalcComboList}'
					},
					name : 'ruleCalcMethod'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Long Day Rule',
					labelWidth : 110,
					valueField : 'id',
					displayField : 'longDayName',
					queryMode : 'local',
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{otLongDayRulesComboList}'
					},
					reference : 'longDayRuleCombo',
					name : 'otRuleLongDayId'
				}]
			}, {
				columnWidth : .22,
				maxWidth : 250,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 130
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Effective-Dated Rows',
					valueField : 'effectiveDate',
					displayField : 'effectiveDate',
					queryMode : 'local',
					bind : {
						store : '{otRuleEffectiveDateComboList}'
					},
					submitValue : false,
					reference : 'effectiveDateList',
					name : 'effectiveDate',
					listeners : {
						select : 'onEffectiveDateSelect'
					}
				}, {
					xtype : 'fieldcontainer',
					layout : {
						type : 'hbox',
						align : 'stretch'
					},
					items : [{
						xtype : 'customnumberfield',
						hideTrigger : true,
						labelWidth : 30,
						width : 90,
						maxLength : 6,
						maxValue : 999,
						fieldLabel : '150',
						labelSeparator : '',
						reference : 'default150xField',
						name : 'default150x'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						hideTrigger : true,
						labelWidth : 30,
						width : 90,
						maxLength : 6,
						maxValue : 999,
						labelSeparator : '',
						fieldLabel : '200',
						reference : 'default200xField',
						name : 'default200x'
					}]

				},

				/*
				 * { xtype : 'numberfield', hideTrigger : true, labelWidth : 20, maxWidth : 70, fieldLabel : '150', labelSeparator : '', name : 'default150X' },
				 */

				{
					xtype : 'customnumberfield',
					maxLength : 7,
					maxWidth : 190,
					hideTrigger : true,
					fieldLabel : 'Week OT after',
					maxValue : 1000,
					reference : 'weekOtAfterField',
					name : 'weekTotal1x'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'OT on Elapsed',
					name : 'otCalcElapsed'
				}]
			}, {
				columnWidth : .21,
				maxWidth : 240,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				margin : '0 0 0 10',
				defaults : {
					labelWidth : 140
				},
				items : [{
					xtype : 'button',
					text : 'Add Multiplier',
					reference : 'btnAddMultiplier',
					handler : function(btn) {
						var me = btn.up('form'), controller = me.up().up().up().controller;

						var nextMultiplier = controller.nextMultiplier ? controller.nextMultiplier : 8;
						controller.nextMultiplier = nextMultiplier + 1;
						controller.toggleOtMultiplierColumn(controller.nextMultiplier);
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'Blank',
					submitValue : false,
					style : 'visibility : hidden'
				},
				/*
				 * { xtype : 'numberfield', hideTrigger : true, labelWidth : 20, maxWidth : 70, labelSeparator : '', fieldLabel : '200', name : 'default200X' },
				 */

				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Week-total Calc Method',
					valueField : 'weekTotalCalcMethod',
					displayField : 'weekTotalCalcMethod',
					queryMode : 'local',
					forceSelection : true,
					allowBlank : false,
					// listConfig : {
					// minWidth : 200
					// },
					bind : {
						store : '{weekTotalComboList}'
					},
					name : 'weekTotalCalcMethod'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Gold on Elapsed',
					name : 'goldCalcElapsed'
				}]
			}, {
				columnWidth : .21,
				maxWidth : 240,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 165
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : 'Blank',
					submitValue : false,
					style : 'visibility : hidden'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 200,
					fieldLabel : 'Count Drive Time in OT Calculation',
					name : 'isDriveTimeInOtCalculation'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Days to Count for Work',
					valueField : 'weekTotalDaysToCount',
					displayField : 'weekTotalDaysToCount',
					queryMode : 'local',
					forceSelection : true,
					allowBlank : false,
					// listConfig : {
					// minWidth : 200
					// },
					bind : {
						store : '{daysToCountComboList}'
					},
					name : 'weekTotalDaysToCount'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Include Travel in Work Total',
					name : 'weekTotalIncludeTravel'
				}]
			}, {
				columnWidth : .16,
				maxWidth : 180,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 120
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : 'Blank',
					submitValue : false,
					style : 'visibility : hidden'
				}, {
					xtype : 'textfield',
					fieldLabel : 'Blank',
					submitValue : false,
					style : 'visibility : hidden'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Split Weekly OT',
					name : 'splitWeeklyOt',
					reference: 'splitWeeklyOt',
					listeners : {
						change : 'isSplitWeeklyOtChanged'
					}
				}, {
					xtype : 'customnumberfield',
					maxLength : 5,
					hideTrigger : true,
					labelWidth : 120,
					fieldLabel : 'Daily Unpaid Travel',
					maxValue : 99,
					name : 'dailyUnPaidTravel'
				}]
			}

			]
		},

		// ///////////////////////////////////////Ot Rule Grid//////////////////////////////////////////////////////
		{
			xtype : 'fieldcontainer',
			border : false,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [

			{
				xtype : 'form',
				border : false,
				reference : 'otMultiplierForm',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					// columnWidth:.25,
					xtype : 'displayfield',
					padding : '5 0 0 0',
					fieldLabel : 'Display',
					labelStyle : 'visibility:hidden',
					submitValue : false,
					labelWidth : 100
				}, {
					columnWidth : .04,
					padding : '45 0 0 0',
					xtype : 'displayfield',
					// submitValue : false,
					reference : 'r1Multiplier',
					name : 'r1Multiplier',
					value : '100'
				}, {
					columnWidth : .04,
					padding : '45 0 0 0',
					xtype : 'displayfield',
					reference : 'r2Multiplier',
					name : 'r2Multiplier',
					value : '150',
					name : 'r2Multiplier'
				},
				{
					columnWidth : .04,
					padding : '45 0 0 0',
					xtype : 'displayfield',
					reference : 'r3Multiplier',
					name : 'r3Multiplier',
					value : '200',
					name : 'r3Multiplier'
				},
				{
					columnWidth : .04,
					padding : '45 0 0 0',
					xtype : 'numberfield',
					hideTrigger : true,
					minValue : 0,
					maxValue : 9999,
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					reference : 'r2MultiplierDup',
					name : 'r2MultiplierDup',
					hidden : true,
				}, {
					columnWidth : .04,
					padding : '45 0 0 0',
					hideTrigger : true,
					minValue : 0,
					maxValue : 9999,
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					xtype : 'numberfield',
					reference : 'r3MultiplierDup',
					name : 'r3MultiplierDup',
					hidden : true,
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					hideTrigger : true,
					minValue : 0,
					maxValue : 9999,
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					padding : '45 0 0 0',
					// value : '250',
					reference : 'r4Multiplier',
					name : 'r4Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					hideTrigger : true,
					decimalPrecision : 6,
					allowDecimals : true,
					minValue : 0,
					maxValue : 9999,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					padding : '45 0 0 0',
					// value : '300',
					reference : 'r5Multiplier',
					name : 'r5Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					minValue : 0,
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					maxValue : 9999,
					padding : '45 0 0 0',
					// value : '400',
					reference : 'r6Multiplier',
					name : 'r6Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					hideTrigger : true,
					padding : '45 0 0 0',
					// value : '500',
					reference : 'r7Multiplier',
					name : 'r7Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					hideTrigger : true,
					padding : '45 0 0 0',
					// value : '600',
					reference : 'r8Multiplier',
					name : 'r8Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					hideTrigger : true,
					padding : '45 0 0 0',
					hidden : true,
					// value : '600',
					reference : 'r9Multiplier',
					name : 'r9Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					hideTrigger : true,
					padding : '45 0 0 0',
					hidden : true,
					// value : '600',
					reference : 'r10Multiplier',
					name : 'r10Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					hideTrigger : true,
					padding : '45 0 0 0',
					hidden : true,
					// value : '600',
					reference : 'r11Multiplier',
					name : 'r11Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					hideTrigger : true,
					hidden : true,
					padding : '45 0 0 0',
					// value : '600',
					reference : 'r12Multiplier',
					name : 'r12Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'numberfield',
					decimalPrecision : 6,
					allowDecimals : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					minValue : 0,
					maxValue : 9999,
					hideTrigger : true,
					hidden : true,
					padding : '45 0 0 0',
					// value : '600',
					reference : 'r13Multiplier',
					name : 'r13Multiplier'
				}, {
					columnWidth : .04,
					xtype : 'label',
					padding : '42 0 0 5',
					text : 'Gold after'
				}, {
					columnWidth : .03,
					xtype : 'displayfield',
					submitValue : false,
					value : 'Gold<br> Rnd <br>1st Hr'
				}, {
					columnWidth : .04,
					// padding: '0 0 0 5px',
					xtype : 'displayfield',
					submitValue : false,
					value : 'Apply<br> OT<br> Ceiling'
				/*
				 * }, { columnWidth : .01, xtype : 'label', submitValue : false, text : ''
				 */
				}, {
					columnWidth : .06,
					xtype : 'displayfield',
					padding : '0 0 0 15',
					submitValue : false,
					value : 'Short<br> Week<br> Proration <br>%'
				}, {
					columnWidth : .06,
					xtype : 'displayfield',
					padding : '0 0 0 15',
					submitValue : false,
					value : 'Travel<br> Min <br>Mult'
				}, {
					columnWidth : .06,
					xtype : 'displayfield',
					// padding: '0 0 0 5',
					submitValue : false,
					value : 'Travel <br>Max<br> Mult'
				}, {
					columnWidth : .06,
					xtype : 'displayfield',
					padding : '0 0 0 -8',
					submitValue : false,
					value : 'Travel <br>Incl. In<br> Min Call'
				}, {
					columnWidth : .06,
					submitValue : false,
					xtype : 'displayfield',
					padding : '0 0 0 -5',
					value : 'Travel > <br>MC Cnts <br>To Gold'
				}, {
					columnWidth : .06,
					// width : 100,
					padding : '0 0 0 -5',
					xtype : 'displayfield',
					submitValue : false,
					value : 'Premium Day'
				}]
			},
			/* end of forth Row */

			/* fifth Row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayCode5Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					// columnWidth:.10,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Day 1-5',
					submitValue : false,
					labelWidth : 100
				}, {
					xtype : 'hiddenfield',
					name : 'dayCode',
					value : '5'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleHeaderId'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleDetailId'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					reference : 'r1Hours',
					name : 'r1Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					name : 'r2Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					name : 'r3Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					name : 'r4Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					name : 'r5Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r6Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					name : 'r7Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					name : 'r8Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r9Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r10Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r11Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r12Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r13Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 2',
					maxLength : 5,
					name : 'goldTimeAfter'
				}, {
					columnWidth : .03,
					margin : '0 0 0 5px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isGoldTimeRound1stHour',
					fieldLabel : ''
				}, {
					columnWidth : .03,
					xtype : 'checkbox',
					margin : '0 0 0 -5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isApplyOtCeiling',
					fieldLabel : ''
				/*
				 * }, { columnWidth : .01, xtype : 'label', text : ''
				 */
				}, {
					columnWidth : .06,
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxValue : 999,
					maxLength : 6,
					name : 'shortWorkProrationPercent'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMinMultiplier'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMaxMultiplier'
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					margin : '0 0 0 5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelMinCall',
					fieldLabel : ''
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelOutsideMcCountsToGold',
					fieldLabel : ''
				}, {
					columnWidth : .07,
					// margin:'0px 0px 0px 0px',
					style : "margin:0 0 0 0 !important;",
					xtype : 'customnumberfield',
					maxValue : 999,
					maxLength : 8,
					decimalPrecision : 6,
					hideTrigger : true,
					name : 'otPremium'
				}]
			},
			/* end of fifth Row */

			/* six Row */

			{
				xtype : 'form',
				border : false,
				reference : 'dayCode6Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					// columnWidth:.10,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Day 6',
					submitValue : false,
					labelWidth : 100
				}, {
					xtype : 'hiddenfield',
					name : 'dayCode',
					value : '6'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleHeaderId'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleDetailId'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r1Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r2Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r3Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r4Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r5Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r6Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r7Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					name : 'r8Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					hidden : true,
					name : 'r9Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					hidden : true,
					name : 'r10Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					hidden : true,
					name : 'r11Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					maxValue : 99,
					hidden : true,
					name : 'r12Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r13Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 2',
					maxLength : 5,
					maxValue : 99,
					name : 'goldTimeAfter'
				}, {
					columnWidth : .03,
					margin : '0 0 0 5px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isGoldTimeRound1stHour',
					fieldLabel : ''
				}, {
					columnWidth : .03,
					xtype : 'checkbox',
					margin : '0 0 0 -5px',// margin : '0 0 0 5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isApplyOtCeiling',
					fieldLabel : ''
				/*
				 * }, { columnWidth : .01, xtype : 'label', text : ''
				 */
				}, {
					columnWidth : .06,
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 6,
					maxValue : 999,
					name : 'shortWorkProrationPercent'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMinMultiplier'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMaxMultiplier'
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					margin : '0 0 0 5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelMinCall',
					fieldLabel : ''
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelOutsideMcCountsToGold',
					fieldLabel : ''
				}, {
					columnWidth : .07,
					// margin:'0px 0px 0px 0px',
					style : "margin:0 0 0 0 !important;",
					xtype : 'customnumberfield',
					decimalPrecision : 6,
					maxLength : 8,
					maxValue : 999,
					hideTrigger : true,
					name : 'otPremium'
				}]
			},
			/* end of six Row */

			/* seven row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayCode7Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					// columnWidth:.10,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Day 7',
					submitValue : false,
					labelWidth : 100
				}, {
					xtype : 'hiddenfield',
					name : 'dayCode',
					value : '7'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleHeaderId'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleDetailId'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r1Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r2Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r3Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r4Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r5Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r6Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r7Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r8Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r9Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r10Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r11Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r12Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r13Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 2',
					maxValue : 99,
					maxLength : 5,
					name : 'goldTimeAfter'
				}, {
					columnWidth : .03,
					margin : '0 0 0 5px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isGoldTimeRound1stHour',
					fieldLabel : ''
				}, {
					columnWidth : .03,
					xtype : 'checkbox',
					margin : '0 0 0 -5px',// margin : '0 0 0 5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isApplyOtCeiling',
					fieldLabel : ''
				/*
				 * }, { columnWidth : .01, xtype : 'label', text : ''
				 */
				}, {
					columnWidth : .06,
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 6,
					maxValue : 999,
					name : 'shortWorkProrationPercent'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMinMultiplier'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMaxMultiplier'
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					margin : '0 0 0 5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelMinCall',
					fieldLabel : ''
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelOutsideMcCountsToGold',
					fieldLabel : ''
				}, {
					columnWidth : .07,
					// margin:'0px 0px 0px 0px',
					style : "margin:0 0 0 0 !important;",
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 8,
					maxValue : 999,
					decimalPrecision : 6,
					name : 'otPremium'
				}]
			},

			/* end of seven row */

			/* eight row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayCodeHForm',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					// columnWidth:.10,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					submitValue : false,
					fieldLabel : 'Holiday',
					labelWidth : 100
				}, {
					xtype : 'hiddenfield',
					name : 'dayCode',
					value : 'H'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleHeaderId'
				}, {
					xtype : 'hiddenfield',
					name : 'otRuleDetailId'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r1Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r2Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r3Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r4Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r5Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r6Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r7Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					name : 'r8Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r9Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r10Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r11Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 0',
					maxValue : 99,
					maxLength : 5,
					hidden : true,
					name : 'r12Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					maxValue : 99,
					hideTrigger : true,
					padding : '5 0 0 0',
					maxLength : 5,
					hidden : true,
					name : 'r13Hours'
				}, {
					columnWidth : .04,
					xtype : 'customnumberfield',
					hideTrigger : true,
					padding : '5 0 0 2',
					maxValue : 99,
					maxLength : 5,
					name : 'goldTimeAfter'
				}, {
					columnWidth : .03,
					margin : '0 0 0 5px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isGoldTimeRound1stHour',
					fieldLabel : ''
				}, {
					columnWidth : .03,
					xtype : 'checkbox',
					margin : '0 0 0 -5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isApplyOtCeiling',
					fieldLabel : ''
				/*
				 * }, { columnWidth : .01, xtype : 'label', text : ''
				 */
				}, {
					columnWidth : .06,
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxValue : 999,
					maxLength : 6,
					name : 'shortWorkProrationPercent'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMinMultiplier'
				}, {
					columnWidth : .05,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 3,
					minValue : 0,
					allowDecimals : false,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					name : 'travelMaxMultiplier'
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					margin : '0 0 0 5px',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelMinCall',
					fieldLabel : ''
				}, {
					columnWidth : .06,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isTravelOutsideMcCountsToGold',
					fieldLabel : ''
				}, {
					columnWidth : .07,
					// margin:'0px 0px 0px 0px',
					style : "margin:0 0 0 0 !important;",
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxValue : 999,
					maxLength : 8,
					decimalPrecision : 6,
					name : 'otPremium'
				}]
			}]
		}]
	},

	// ////////////////////////////////////////End of Rule Grid //////////////////////////////////////////////

	{
		xtype : 'container',
		layout : 'hbox',
		padding : '0 5 0 10',
		items : [{
			xtype : 'displayfield',
			labelWidth : 110,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			submitValue : false,
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 10,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			submitValue : false,
			name : 'updateDatetime'
		}]
	}]
});