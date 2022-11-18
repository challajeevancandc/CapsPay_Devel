/**
 * meal penalty rules form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	// extend:'Ext.form.Panel',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'rules-mprulesform',
	bodyPadding : '5 5 5 5',
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 140,
		labelSeparator : '',
		anchor : '100%'
	},
	items : [{
		xtype : 'fieldset',
		border : false,
		items : [{
			xtype : 'form',
			reference : 'mpRuleNameForm',
			border : false,
			autoHeight : true,
			// layout : 'column',
			items : [{
				xtype : 'textfield',
				fieldLabel : 'Meal Penalty Id',
				width : '40%',
				hidden : true,
				name : 'mpRuleId'
			}, {
				xtype : 'textfield',
				fieldLabel : 'updateCount',
				width : '40%',
				hidden : true,
				name : 'updateCount'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Mp Name',
				maxWidth : 510,
				width : '50%',
				maxLength : 45,
				allowBlank : false,
				reference : 'mpNameField',
				name : 'mpName'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				// margin : '0 0 0 10',
				grow : true,
				// labelWidth : 160,
				height : 40,
				maxWidth : 510,
				maxLength : 255,
				width : '50%',
				allowBlank : false,
				name : 'description'
			}]
		}]
	},
	/* first Row */
	{
		xtype : 'fieldset',
		style : 'padding-top : 5px;',
		items : [{
			xtype : 'form',
			reference : 'mpRuleDetailForm',
			border : false,
			autoHeight : true,
			items : [{
				xtype : 'hiddenfield',
				name : 'mpRuleDetailId'
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
					width : '40%',
					maxWidth : 250,
					allowBlank : false,
					format : Helper.getDefaultDateFormat(),
					reference : 'effectiveDate',
					name : 'effectiveDate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Effective-Dated Rows',
					valueField : 'effectiveDate',
					displayField : 'effectiveDate',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '40%',
					maxWidth : 250,
					queryMode : 'local',
					bind : {
						store : '{mpRulesEffectiveDateComboList}'
					},
					submitValue : false,
					reference : 'effectiveDateList',
					name : 'effectiveDate',
					listeners : {
						select : 'onEffectiveDateSelect'
					}
				}, {
					xtype : 'tbspacer',
					width : 85
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'MP Buyout',
					labelWidth : 75,
					hideTrigger : true,
					maxLength : 9,
					maxWidth : 135,
					width : '20%',
					margin : '0 0 0 10',
					reference : 'txtMpBuyoutAmount',
					name : 'mpBuyoutAmount'
				}]
			},

			/* end of first Row */
			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'customnumberfield',
					fieldLabel : 'Min Meal Length(Mins)',
					width : '30%',
					decimalPrecision : 0,
					maxWidth : 200,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 3,
					reference : 'nfMealLengthMinimum',
					name : 'mealLengthMinimum',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Max Meal Length(Mins)',
					labelWidth : 140,
					width : '40%',
					maxWidth : 200,
					margin : '0 0 0 10',
					decimalPrecision : 0,
					hideTrigger : true,
					maxLength : 3,
					reference : 'nfMealLengthMaximum',
					name : 'mealLengthMaximum',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'fieldcontainer',
					labelWidth : 160,
					margin : '0 0 0 10',
					//width : '50%',
					fieldLabel : 'Only 1 Meal Within(Hours)',
					layout : 'hbox',
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						width : 55,
						valueField : 'code',
						displayField : 'value',
						queryMode : 'local',
						bind : {
							store : '{only1MealComboList}'
						},
						maxLength : 5,
						name : 'only1MealWithinCode'
					}, {
						xtype : 'customnumberfield',
						width : 80,
						padding : '0 0 0 5',
						hideTrigger : true,
						decimalPrecision : 4,
						maxLength : 8,
						name : 'only1MealWithinAmount'
					}]
				}]
			},

			/* second Row */
			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'customnumberfield',
					fieldLabel : 'Last Meal Total Work Minimum (Hrs)',
					decimalPrecision : 4,
					width : '50%',
					maxWidth : 200,
					hideTrigger : true,
					maxLength : 8,
					maxValue : 999,
					name : 'lastMealTotalWorkMinimum',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Meal 2 Same As Meal 1',
					labelWidth : 140,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '5 0 0 10',
					width : '30%',
					maxWidth : 200,
					name : 'meal2SameAsMeal1'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Max Meals with Penalties',
					decimalPrecision : 0,
					labelWidth : 160,
					margin : '5 0 0 10',
					width : '30%',
					maxWidth : 220,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 3,
					name : 'maximumMealsWithPenalty',
					value : '0'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'customnumberfield',
					hideTrigger : true,
					allowDecimals : false,
					decimalPrecision : 0,
					fieldLabel : 'Grace Period (Mins)',
					maxLength : 3,
					width : '50%',
					maxWidth : 200,
					name : 'gracePeriod',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'checkbox',
					// labelWidth:80,
					fieldLabel : 'Grace 2 Diff',
					inputValue : 1,
					uncheckedValue : 0,
					checked : false,
					width : '30%',
					maxWidth : 200,
					margin : '0 0 0 10',
					name : 'gracePeriod2Diff',
					reference : 'cbGracePeriod2Diff'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Grace Period 2 (Mins)',
					reference : 'graceperiod2txt',
					labelWidth : 160,
					width : '30%',
					maxWidth : 220,
					margin : '0 0 0 10',
					hideTrigger : true,
					allowDecimals : false,
					maxLength : 3,
					bind : {
						hidden : '{!cbGracePeriod2Diff.checked}'
					},
					name : 'gracePeriod2',
					value : '0'
				}, {
					xtype : 'displayfield',
					width : '30%',
					maxWidth : 220,
					margin : '0 0 0 10',
					bind : {
						hidden : '{cbGracePeriod2Diff.checked}'
					},
					visibile : false
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'customnumberfield',
					fieldLabel : 'Wrap Grace Period(Mins)',
					decimalPrecision : 0,
					width : '50%',
					maxWidth : 200,
					hideTrigger : true,
					allowDecimals : false,
					maxLength : 3,
					name : 'wrapGracePeriod',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'numberfield',
					fieldLabel : 'First or Only Interval(Mins)',
					labelWidth : 140,
					hideTrigger : true,
					allowDecimals : false,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 200,
					maxLength : 3,
					reference : 'nfIntervalMinutes',
					name : 'intervalMinutes',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Subsequent Interval (Mins)',
					labelWidth : 160,
					decimalPrecision : 0,
					margin : '5 0 0 10',
					width : '30%',
					maxWidth : 220,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 3,
					name : 'intervalMinutes2',
					value : '0'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Allow French Hours',
					inputValue : 1,
					uncheckedValue : 0,
					width : '50%',
					maxWidth : 200,
					name : 'allowFrenchHours'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Meal Nd In Gold Time',
					labelWidth : 140,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					width : '20%',
					maxWidth : 150,
					reference : 'cbMealNdInGoldTime',
					name : 'mealNdInGoldTime'
				}, {
					xtype : 'checkbox',
					labelWidth : 63,
					fieldLabel : 'Meals Nd',
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 20',
					width : '10%',
					maxWidth : 60,
					reference : 'cbMealsNd',
					name : 'mealsNd'
				}, {
					xtype : 'tbspacer',
					width : 20
				}, {
					xtype : 'checkbox',
					labelWidth : 160,
					fieldLabel : 'Subtract Meal In Gold Time',
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 200,
					reference : 'cbSubtractMealInGoldTime',
					name : 'subtractMealInGoldTime'
				}]
			},

			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Last Meal Walking Allowed',
					width : '50%',
					maxWidth : 200,
					inputValue : 1,
					uncheckedValue : 0,
					name : 'lastMealWalkingAllowed'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Last Meal Walking Grace Period (Mins)',
					decimalPrecision : 0,
					labelWidth : 140,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 3,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 200,
					name : 'lastMealWalkingGracePeriod',
					value : '0'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'NDB Cut-off Interval (Hours)',
					labelWidth : 160,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 220,
					decimalPrecision : 4,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 7,
					name : 'ndbCutoffInterval',
					value : '0'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Portal to Portal',
					inputValue : 1,
					uncheckedValue : 0,
					width : '20%',
					maxWidth : 200,
					name : 'portalToPortal'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Include Travel AM',
					labelWidth : 140,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					width : '20%',
					maxWidth : 200,
					name : 'includeTravelAM'
				}, {
					xtype : 'tbspacer',
					width : 50
				}, {
					xtype : 'checkbox',
					labelWidth : 160,
					fieldLabel : 'Include Travel PM',
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					width : '20%',
					maxWidth : 200,
					name : 'includeTravelPM'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Include Makeup AM',
					inputValue : 1,
					uncheckedValue : 0,
					width : '20%',
					maxWidth : 160,
					labelWidth : 120,
					name : 'includeMakeupAM'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Include Makeup PM',
					labelWidth : 120,
					inputValue : 1,
					uncheckedValue : 0,
					margin : '0 0 0 10',
					width : '20%',
					maxWidth : 140,
					name : 'includeMakeupPM'
				}]
			}]
		},
		/*
		 * { xtype : 'fieldcontainer', layout : 'hbox', items : [ { xtype : 'checkbox', fieldLabel : 'Include Makeup AM', inputValue : 1, uncheckedValue : 0, width : '50%', maxWidth : 200, name : 'inclMkupAM' }, { xtype : 'tbspacer', width : 50 }, { xtype : 'checkbox', fieldLabel : 'Include Makeup
		 * PM', labelWidth : 140, inputValue : 1, uncheckedValue : 0, margin : '0 0 0 10', width : '30%', maxWidth : 200, name : 'inclMkupPM' } ] }
		 */
		{
			xtype : 'fieldcontainer',
			border : false,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
				xtype : 'form',
				border : false,
				reference : 'mpRuleMealForm',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Meal',
					labelStyle : 'visibility:hidden',
					labelWidth : 40
				}, {
					columnWidth : .05,
					xtype : 'label',
					html : 'Elapsed Min<br>(Hours)'
				}, {
					columnWidth : .05,
					xtype : 'label',
					html : 'Elapsed Max<br>(Hours)'
				}, {
					columnWidth : .05,
					xtype : 'label',
					html : '<br><br>Intervals'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 1'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					html : '<br><br>Hr',
					margin : '0 0 0 3px'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 2'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 3'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 4'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 5'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .10,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br>Interval X<br>Max'
				}]
			},
			/* end of fifth Row */

			/* six Row */

			{
				xtype : 'form',
				border : false,
				reference : 'meal1Form',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Meal 1',
					labelWidth : 40
				}, {
					xtype : 'hiddenfield',
					name : 'mealNumber',
					value : '1'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleDetailId'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleMealId'
				}, {
					xtype : 'hiddenfield',
					name : 'isWeeklyMeal',
					value : '0'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMinimum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMaximum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					hideTrigger : true,
					decimalPrecision : 0,
					maxLength : 2,
					minValue : 0,
					name : 'mealIntervals',
					reference : 'nfMeal1Intervals',
					allowDecimals : false,
					value : '0'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval1Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval1Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval1PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval2Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval2Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval2PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval3Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval3Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval3PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval4Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval4Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval4PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval5Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval5Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval5PayHour'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					maxLength : 3,
					decimalPrecision : 0,
					name : 'mealIntervalXMaximum',
					hideTrigger : true,
					padding : '5 0 0 15',
					minValue : 0,
					value : 0
				}]
			},
			/* end of six Row */

			/* seven row */
			{
				xtype : 'form',
				border : false,
				reference : 'meal2Form',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Meal 2',
					labelWidth : 40
				}, {
					xtype : 'hiddenfield',
					name : 'mealNumber',
					value : '2'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleDetailId'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleMealId'
				}, {
					xtype : 'hiddenfield',
					name : 'isWeeklyMeal',
					value : '0'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMinimum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMaximum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					decimalPrecision : 0,
					hideTrigger : true,
					maxLength : 2,
					minValue : 0,
					name : 'mealIntervals',
					allowDecimals : false,
					value : '0'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval1Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval1Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval1PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval2Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval2Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval2PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval3Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval3Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval3PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval4Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval4Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval4PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval5Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval5Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval5PayHour'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					maxLength : 3,
					decimalPrecision : 0,
					name : 'mealIntervalXMaximum',
					hideTrigger : true,
					padding : '5 0 0 15',
					minValue : 0,
					value : 0
				}]
			},

			/* end of seven row */

			/* eight row */
			{
				xtype : 'form',
				border : false,
				reference : 'meal3Form',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Meal 3',
					labelWidth : 40
				}, {
					xtype : 'hiddenfield',
					name : 'mealNumber',
					value : '3'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleDetailId'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleMealId'
				}, {
					xtype : 'hiddenfield',
					name : 'isWeeklyMeal',
					value : '0'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMinimum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMaximum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 2,
					minValue : 0,
					name : 'mealIntervals',
					decimalPrecision : 0,
					value : '0'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval1Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval1Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval1PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval2Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval2Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval2PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval3Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval3Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval3PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval4Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval4Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval4PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval5Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval5Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval5PayHour'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					maxLength : 3,
					name : 'mealIntervalXMaximum',
					decimalPrecision : 0,
					hideTrigger : true,
					padding : '5 0 0 15',
					minValue : 0,
					value : 0
				}]
			}]
		},
		
		//Weekly Meal
		{
			xtype : 'fieldcontainer',
			border : false,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
				xtype : 'form',
				border : false,
				reference : 'mpRuleMealForm',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Meal',
					labelStyle : 'visibility:hidden',
					labelWidth : 40
				}, {
					columnWidth : .05,
					xtype : 'label',
					html : 'Elapsed Min MPs'
				}, {
					columnWidth : .05,
					xtype : 'label',
					html : 'Elapsed Max MPs'
				}, {
					columnWidth : .05,
					xtype : 'label',
					html : '<br><br>Intervals'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 1'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					html : '<br><br>Hr',
					margin : '0 0 0 3px'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 2'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 3'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 4'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .07,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br><br>Interval 5'
				}, {
					columnWidth : .05,
					xtype : 'label',
					margin : '0 0 0 4px',
					html : '<br><br>Flat'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 3px',
					html : '<br><br>Hr'
				}, {
					columnWidth : .10,
					xtype : 'label',
					padding : '5 0 0 15',
					html : '<br>Interval X<br>Max'
				}]
			},
			/* end of fifth Row */

			/* six Row */

			{
				xtype : 'form',
				border : false,
				reference : 'weeklyMeal1Form',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Weekly Meal 1',
					labelWidth : 40,
					layout: {
						pack: 'center'
					}
        			
				}, {
					xtype : 'hiddenfield',
					name : 'mealNumber',
					value : '1'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleDetailId'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleMealId'
				}, {
					xtype : 'hiddenfield',
					name : 'isWeeklyMeal',
					value : '1'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMinimum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMaximum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					hideTrigger : true,
					decimalPrecision : 0,
					maxLength : 2,
					minValue : 0,
					name : 'mealIntervals',
					reference : 'nfMeal1Intervals',
					allowDecimals : false,
					value : '0'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval1Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval1Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval1PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval2Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval2Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval2PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval3Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval3Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval3PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval4Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval4Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval4PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval5Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval5Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval5PayHour'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					maxLength : 3,
					decimalPrecision : 0,
					name : 'mealIntervalXMaximum',
					hideTrigger : true,
					padding : '5 0 0 15',
					minValue : 0,
					value : 0
				}]
			},
			/* end of six Row */

			/* seven row */
			{
				xtype : 'form',
				border : false,
				reference : 'weeklyMeal2Form',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Weekly Meal 2',
					labelWidth : 40
				}, {
					xtype : 'hiddenfield',
					name : 'mealNumber',
					value : '2'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleDetailId'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleMealId'
				}, {
					xtype : 'hiddenfield',
					name : 'isWeeklyMeal',
					value : '1'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMinimum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMaximum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					decimalPrecision : 0,
					hideTrigger : true,
					maxLength : 2,
					minValue : 0,
					name : 'mealIntervals',
					allowDecimals : false,
					value : '0'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval1Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval1Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval1PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval2Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval2Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval2PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval3Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval3Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval3PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval4Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval4Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval4PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval5Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval5Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval5PayHour'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					maxLength : 3,
					decimalPrecision : 0,
					name : 'mealIntervalXMaximum',
					hideTrigger : true,
					padding : '5 0 0 15',
					minValue : 0,
					value : 0
				}]
			},

			/* end of seven row */

			/* eight row */
			{
				xtype : 'form',
				border : false,
				reference : 'weeklyMeal3Form',
				defaults : {
					padding : '5 0 0 0',
					labelSeparator : ''
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Weekly Meal 3',
					labelWidth : 40
				}, {
					xtype : 'hiddenfield',
					name : 'mealNumber',
					value : '3'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleDetailId'
				}, {
					xtype : 'hiddenfield',
					name : 'mpRuleMealId'
				}, {
					xtype : 'hiddenfield',
					name : 'isWeeklyMeal',
					value : '1'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMinimum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 4,
					maxValue : 999,
					maxLength : 8,
					name : 'mealElapsedMaximum',
					value : '0.00'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 2,
					minValue : 0,
					name : 'mealIntervals',
					decimalPrecision : 0,
					value : '0'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval1Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval1Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval1PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval2Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval2Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval2PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval3Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval3Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval3PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval4Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval4Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval4PayHour'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					valueField : 'code',
					displayField : 'value',
					queryMode : 'local',
					selectOnFocus : true,
					store : {
						type : 'mpRuleInterval'
					},
					padding : '5 0 0 15',
					name : 'mealInterval5Code'
				}, {
					columnWidth : .05,
					xtype : 'customnumberfield',
					minValue : 0,
					maxValue : 9999999,
					name : 'mealInterval5Amount',
					maxLength : 9
				}, {
					columnWidth : .02,
					margin : '0 0 0 3px',
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mealInterval5PayHour'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					maxLength : 3,
					name : 'mealIntervalXMaximum',
					decimalPrecision : 0,
					hideTrigger : true,
					padding : '5 0 0 15',
					minValue : 0,
					value : 0
				}]
			}]
		}]
		
	},
	/* end of eight row */
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '2 0 0 10',
		items : [{
			xtype : 'displayfield',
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
		}]
	}]
});