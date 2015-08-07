/**
 * meal penalty rules form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	// extend:'Ext.form.Panel',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'rules-mprulesform',
	bodyPadding : '20 0 20 0',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldset',
		border : '0 0 2 0',
		items : [ {
			xtype : 'textfield',
			fieldLabel : 'Id Meal Penalty',
			width : '40%',
			hidden : true,
			labelWidth : 110,
			name : 'id'
		}, {
			xtype : 'textfield',
			fieldLabel : 'updateCount',
			width : '40%',
			hidden : true,
			labelWidth : 110,
			name : 'updateCount'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Mp Name',
			width : '40%',
			labelWidth : 110,
			maxLength : 45,
			name : 'mpName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			width : '40%',
			labelWidth : 110,
			maxLength : 255,
			name : 'description'
		} ]
	},
	/* first Row */
	{
		xtype : 'container',
		defaults : {
			padding : '0 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .25,
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			labelWidth : 110,
			name : 'effectiveDate'
		}, {
			columnWidth : .3,
			xtype : 'combo',
			labelWidth : 140,
			fieldLabel : 'Effective-Dated Rows',
			name : 'effectiveDateRows'
		}, {
			columnWidth : .2,
			xtype : 'numberfield',
			hideTrigger : true,
			labelWidth : 70,
			maxLength : 9,
			fieldLabel : 'MP Buyout',
			name : 'mpBuyoutAmt',
			value : '0'
		} ]
	},
	/* end of first Row */

	/* second Row */

	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10',
			labelAlign : 'top',
			labelSeparator : '',
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .12,
			xtype : 'numberfield',
			allowDecimals : false,
			hideTrigger : true,
			fieldLabel : 'Min Meal <br>Length(Mins)',
			labelWidth : 110,
			maxLength : 3,
			name : 'mealLenMin'
		}, {
			columnWidth : .12,
			xtype : 'numberfield',
			hideTrigger : true,
			allowDecimals : false,
			fieldLabel : 'Max Meal <br>Length(Mins)',
			labelWidth : 110,
			maxLength : 3,
			name : 'mealLenMax'
		}, {
			columnWidth : .20,
			xtype : 'fieldcontainer',
			labelWidth : 150,
			margin:'17 0 0 0',
			labelAlign : 'top',
			fieldLabel : 'Only 1 Meal Within(Hours)',
			layout : 'hbox',
			items : [ {
				xtype : 'customcombo',
				width : 50,
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{only1MealList}'
				},
				maxLength : 5,
				// listConfig : {
				// minWidth : 200
				// },
				name : 'only1MealWithinCode'
			}, {
				xtype : 'numberfield',
				// width:70,
				flex : 1,
				padding : '0 0 0 5',
				hideTrigger : true,
				maxLength : 8,
				name : 'only1MealWithinAmt'
			} ]
		}, {
			columnWidth : .12,
			xtype : 'numberfield',
			hideTrigger : true,
			labelWidth : 140,
			fieldLabel : 'Last Meal Total <br>Work Minimum(Hrs)',
			maxLength : 8,
			name : 'lastMealTotalWorkMin'
		}, {
			columnWidth : .12,
			xtype : 'checkbox',
			labelWidth : 150,
			fieldLabel : 'Meal 2 Same <br>As Meal 1',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'meal2SameAsMeal1'
		}, {
			columnWidth : .12,
			xtype : 'numberfield',
			allowDecimals : false,
			hideTrigger : true,
			labelWidth : 150,
			fieldLabel : 'Max Meals with <br>Penalties',
			maxLength : 3,
			name : 'maxMealsWithPenalty'
		} ]
	},

	/* end of second Row */

	/* third Row */

	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10',
			labelAlign : 'top',
			labelSeparator : '',
			labelWidth : 100
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			allowDecimals : false,
			fieldLabel : 'Grace Period <br>(Mins)',
			labelWidth : 110,
			maxLength : 3,
			name : 'gracePeriod'
		}, {
			columnWidth : .06,
			xtype : 'checkbox',
			// labelWidth:100,
			fieldLabel : 'Grace 2<br>Diff',
			inputValue : 1,
			uncheckedValue : 0,
			checked:false,
			name : 'gracePeriod2Diff',
			reference : 'cbGracePeriod2Diff'
		},
		{
			columnWidth : .1,
			xtype : 'numberfield',
			reference:'graceperiodtxt',
			hideTrigger : true,
			allowDecimals : false,
			// labelWidth:100,
			fieldLabel : 'Grace Period 2 <br>(Mins)',
			maxLength : 3,
			bind : {
				hidden : '{!cbGracePeriod2Diff.checked}'
			},
//			visibile:false,
			name : 'gracePeriod2'
		}, 
		{
			columnWidth : .1,
			xtype : 'displayfield',
			bind : {
				hidden : '{cbGracePeriod2Diff.checked}'
			},
			visibile:false
		}, 
		{
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			allowDecimals : false,
			// labelWidth:100,
			fieldLabel : 'Wrap Grace <br>Period(Mins)',
			maxLength : 3,
			name : 'wrapGracePeriod'
		}, {
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			allowDecimals : false,
			// labelWidth:100,
			fieldLabel : 'First or Only <br>Interval(Mins)',
			maxLength : 3,
			name : 'intervalMins'
		}, {
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			allowDecimals : false,
			// labelWidth:100,
			fieldLabel : 'Subsequent <br>Interval (Mins)',
			maxLength : 3,
			name : 'intervalMins2'
		}, {
			columnWidth : .1,
			xtype : 'checkbox',
			// labelWidth:100,
			fieldLabel : 'Allow French <br>Hours',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'allowFrenchHours'
		},

		{
			columnWidth : .1,
			xtype : 'checkbox',
			// labelWidth:100,
			fieldLabel : 'Meal Nd In <br>Gold Time',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealNdInGoldTime'
		}, {
			columnWidth : .05,
			xtype : 'checkbox',
			labelWidth : 40,
			fieldLabel : 'Meals Nd',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealsNd'
		}, {
			columnWidth : .1,
			xtype : 'checkbox',
			labelWidth : 120,
			fieldLabel : 'Subtract Meal In <br>Gold Time',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'subtractMealInGoldTime'
		} ]
	},

	/* end of third Row */

	/* forth Row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10',
			labelAlign : 'top',
			labelSeparator : '',
			labelWidth : 100
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .1,
			xtype : 'checkbox',
			fieldLabel : 'Last Meal<br> Walking Allowed',
			labelWidth : 110,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'lastMealWalkingAllowed'
		}, {
			columnWidth : .15,
			xtype : 'numberfield',
			allowDecimals : false,
			hideTrigger : true,
			maxLength : 3,
			fieldLabel : 'Last Meal Walking <br>Grace Period (Mins)',
			name : 'lastMealWalkingGracePeriod'
		},

		{
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			fieldLabel : 'NDB Cut-off <br>Interval (Hours)',
			maxLength : 7,
			name : 'ndbCutoffInterval'
		}, {
			columnWidth : .1,
			xtype : 'checkbox',
			fieldLabel : 'Portal to <br>Portal',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'portalToPortal'
		}, {
			columnWidth : .1,
			xtype : 'checkbox',
			fieldLabel : 'Include <br>Travel AM',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'inclTravelAM'
		}, {
			columnWidth : .1,
			xtype : 'checkbox',
			fieldLabel : 'Include <br>Travel PM',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'inclTravelPM'
		},

		{
			columnWidth : .1,
			xtype : 'checkbox',
			fieldLabel : 'Include <br>Makeup AM',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'inclMkupAM'
		}, {
			columnWidth : .1,
			xtype : 'checkbox',
			fieldLabel : 'Include <br>Makeup PM',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'inclMkupPM'
		} ]
	},
	/* end of forth Row */

	/* fifth Row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 5',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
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
			html : '<br><br>Flat'
		}, {
			columnWidth : .02,
			xtype : 'label',
			html : '<br><br>Hr'
		}, {
			columnWidth : .07,
			xtype : 'label',
			padding : '5 0 0 15',
			html : '<br><br>Interval 2'
		}, {
			columnWidth : .05,
			xtype : 'label',
			html : '<br><br>Flat'
		}, {
			columnWidth : .02,
			xtype : 'label',
			html : '<br><br>Hr'
		}, {
			columnWidth : .07,
			xtype : 'label',
			padding : '5 0 0 15',
			html : '<br><br>Interval 3'
		}, {
			columnWidth : .05,
			xtype : 'label',
			html : '<br><br>Flat'
		}, {
			columnWidth : .02,
			xtype : 'label',
			html : '<br><br>Hr'
		}, {
			columnWidth : .07,
			xtype : 'label',
			padding : '5 0 0 15',
			html : '<br><br>Interval 4'
		}, {
			columnWidth : .05,
			xtype : 'label',
			html : '<br><br>Flat'
		}, {
			columnWidth : .02,
			xtype : 'label',
			html : '<br><br>Hr'
		}, {
			columnWidth : .07,
			xtype : 'label',
			padding : '5 0 0 15',
			html : '<br><br>Interval 5'
		}, {
			columnWidth : .05,
			xtype : 'label',
			html : '<br><br>Flat'
		}, {
			columnWidth : .02,
			xtype : 'label',
			html : '<br><br>Hr'
		}, {
			columnWidth : .10,
			xtype : 'label',
			padding : '5 0 0 15',
			html : '<br>Interval X<br>Max'
		} ]
	},
	/* end of fifth Row */

	/* six Row */

	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 5',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Meal 1',
			labelWidth : 40
		}, {
			xtype:'hiddenfield',
			name:'mealNumber',
			value:'1'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 8,
			name : 'mealElapsedMin',
			value : '0.00'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 8,
			name : 'mealElapsedMax',
			value : '0.00'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 2,
			minValue : 0,
			name : 'mealIntervals',
			allowDecimals : false,
			value : '0'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval1Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval1Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval1PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval2Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval2Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval2PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval3Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval3Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval3PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval4Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval4Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval4PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval5Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval5Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval5PayHour'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			maxLength : 3,
			name : 'mealIntervalXMax',
			hideTrigger : true,
			padding : '5 0 0 15',
			minValue : 0,
			value : 0
		} ]
	},
	/* end of six Row */

	/* seven row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 5',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Meal 2',
			labelWidth : 40
		}, {
			xtype:'hiddenfield',
			name:'mealNumber',
			value:'2'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 8,
			name : 'mealElapsedMin',
			value : '0.00'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 8,
			name : 'mealElapsedMax',
			value : '0.00'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 2,
			minValue : 0,
			name : 'mealIntervals',
			allowDecimals : false,
			value : '0'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval1Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval1Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval1PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval2Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval2Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval2PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval3Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval3Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval3PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval4Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval4Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval4PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval5Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval5Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval5PayHour'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			maxLength : 3,
			name : 'mealIntervalXMax',
			hideTrigger : true,
			padding : '5 0 0 15',
			minValue : 0,
			value : 0
		} ]
	},

	/* end of seven row */

	/* eight row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 5',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Meal 3',
			labelWidth : 40
		}, {
			xtype:'hiddenfield',
			name:'mealNumber',
			value:'3'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 8,
			name : 'mealElapsedMin',
			value : '0.00'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 8,
			name : 'mealElapsedMax',
			value : '0.00'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 2,
			minValue : 0,
			name : 'mealIntervals',
			allowDecimals : false,
			value : '0'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval1Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval1Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval1PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval2Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval2Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval2PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval3Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval3Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval3PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval4Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval4Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval4PayHour'
		}, {
			columnWidth : .07,
			xtype : 'customcombo',
			bind : {
				store : '{intervalsList}'
			},
			padding : '5 0 0 15',
			name : 'mealInterval5Code'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			name : 'mealInterval5Amt',
			maxLength : 9
		}, {
			columnWidth : .02,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'mealInterval5PayHour'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			maxLength : 3,
			name : 'mealIntervalXMax',
			hideTrigger : true,
			padding : '5 0 0 15',
			minValue : 0,
			value : 0
		} ]
	},
	/* end of eight row */
	{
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