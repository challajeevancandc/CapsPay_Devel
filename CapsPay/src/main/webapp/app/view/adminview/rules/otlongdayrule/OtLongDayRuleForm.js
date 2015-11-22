Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OtLongDayRuleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-otlongdayruleform',
	bodyPadding : '5 0 5 0',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 130,
		anchor : '100%'
	},
	items : [ {
		xtype : 'form',
		border : false,
		margin : '0 10 0 10',
		reference : 'otLongDayRuleInfoForm',
		items : [ 
		 // hidden field used to save or update form detail        
         {
        	 xtype : 'hiddenfield',
        	 name : 'otLongDayRuleId'
         },
         {
        	 xtype : 'hiddenfield',
        	 name : 'updateCount'
         },
         // end of hidden field
		{
			xtype : 'customtextfield',
			fieldLabel : 'Long Day Rule Name',
			maxWidth : 625,
			allowBlank : false,
			maxLength : 45,
			reference : 'longDayNameField',
			name : 'longDayName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			allowBlank : false,
			maxWidth : 625,
			maxLength : 255,
			name : 'description'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isActive'
		},
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [ {
				xtype : 'customnumberfield',
				fieldLabel : 'Num Hours',
				width : '50%',
				maxWidth : 200,
				maxLength : 8,
				name : 'numberOfHours'
			}, {
				xtype : 'tbspacer',
				width : 35
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Penalty Hours',
				labelWidth : 90,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 150,
				maxLength : 8,
				name : 'penaltyStartHours'
			}  ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Include Travel',
				inputValue : 1,
				uncheckedValue : 0,
				width : '50%',
				maxWidth : 200,
				name : 'includeTravel'
			}, {
				xtype : 'tbspacer',
				width : 35
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Elapsed',
				labelWidth : 90,
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 150,
				name : 'elapsedHours'
			},{
				xtype : 'tbspacer',
				width : 30
			}, {
				xtype : 'checkbox',
				labelWidth : 170,
				fieldLabel : 'Replace Hours After Penalty',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 200,
				name : 'replaceHoursAfterPenalty'
			}  ]
		}
		]
	}, 
	
	/*{
		xtype : 'fieldset',
		border : '0 0 1 0',
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [ {
				xtype : 'numberfield',
				fieldLabel : 'Num Hours',
				width : '50%',
				maxWidth : 200,
				hideTrigger : true,
				maxLength : 8,
				name : 'numberOfHours'
			}, {
				xtype : 'tbspacer',
				width : 35
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Penalty Hours',
				labelWidth : 90,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 150,
				allowDecimals : false,
				hideTrigger : true,
				maxLength : 3,
				name : 'penaltyStartHours'
			}  ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Include Travel',
				inputValue : 1,
				uncheckedValue : 0,
				width : '50%',
				maxWidth : 200,
				name : 'includeTravel'
			}, {
				xtype : 'tbspacer',
				width : 35
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Elapsed',
				labelWidth : 90,
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 150,
				name : 'elapsedHours'
			},{
				xtype : 'tbspacer',
				width : 30
			}, {
				xtype : 'checkbox',
				labelWidth : 170,
				fieldLabel : 'Replace Hours After Penalty',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 200,
				name : 'replaceHoursAfterPenalty'
			}  ]
		},
		{
			xtype : 'fieldcontainer',
			fieldLabel : 'Effective Date',
			layout : 'hbox',
			items : [ {
				xtype : 'datefield',
				width :100,
				format : Helper.getDefaultDateFormat(),
				name : 'effectiveDate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				width :110,
				padding : '0 0 0 10',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				name : 'effectiveDate1'
			} ]
		} ]
	},
	*/
	
	
	/* first row */
	{
		xtype : 'fieldset',
		border : '1 0 0 0',
		items : [ 
	 		{
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				fieldLabel : 'Effective Date',
				layout : 'hbox',
				items : [ {
					xtype : 'datefield',
					allowBlank : false,
					width :100,
					format : Helper.getDefaultDateFormat(),
					reference : 'effectiveDate',
					name : 'effectiveDate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					width :110,
					padding : '0 0 0 10',
					valueField : 'effectiveDate',
					displayField : 'effectiveDate',
					reference : 'effectiveDateList',
					queryMode : 'local',
					bind : {
						store : '{otLongDayRuleEfectiveDateComboList}'
					},
					submitValue : false,
					name : 'effectiveDate',
					listeners : {
						select : 'onEffectiveDateSelect'
					}
				} ]
			},    
		    {
			xtype : 'container',
			defaults : {
				padding : '5 0 0 10'
			},
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [ {
				columnWidth : .04,
				padding : '5 0 0 0',
				xtype : 'label',
				text : 'Band'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : '# of intervals'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'length in mins'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'day 1-5 type'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'day 1-5 penalty'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'day 6 type'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'day 6 penalty'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'day 7 type'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'day 7 penalty'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'holiday type'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'holiday penalty'
			}

			]
		},
		/* end of first row */

		/* second row */
		{
			xtype : 'form',
			border : false,
			reference : 'bandNumber1Form',
			defaults : {
				padding : '5 0 0 10'
			},
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [ {
				columnWidth : .04,
				padding : '5 0 0 0',
				xtype : 'label',
				text : '1'
			}, {
				xtype : 'hiddenfield',
				name : 'bandNumber',
				value : '1'
			},
			{
				xtype : 'hiddenfield',
				name : 'otLongDayRuleId'
			},
			{
				xtype : 'hiddenfield',
				name : 'otLongDayRuleDetailId'
			},
			{
				columnWidth : .07,
				xtype : 'customnumberfield',
				hideTrigger : true,
				minValue : 0,
				value : 0,
				maxValue : 99,
				decimalPrecision : 0,
				name : 'intervals'
			}, {
				columnWidth : .07,
				xtype : 'customnumberfield',
				hideTrigger : true,
				minValue : 0,
				value : 0,
				maxValue : 9999,
				decimalPrecision : 0,
				name : 'lengthInMinutes',
				value : '0'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day5TypeCombo',
				name : 'day5Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day5PenaltyCombo',
				name : 'day5Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day6TypeCombo',
				name : 'day6Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day6PenaltyCombo',
				name : 'day6Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day7TypeCombo',
				name : 'day7Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day7PenaltyCombo',
				name : 'day7Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'holidayTypeCombo',
				name : 'holidayType'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'holidayPenaltyCombo',
				name : 'holidayPenalty'
			}

			]
		},
		/* end of second row */

		/* third row */
		{
			xtype : 'form',
			border : false,
			reference : 'bandNumber2Form',
			defaults : {
				padding : '5 0 0 10'
			},
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [ {
				columnWidth : .04,
				padding : '5 0 0 0',
				xtype : 'label',
				text : '2'
			}, {
				xtype : 'hiddenfield',
				name : 'bandNumber',
				value : '2'
			},
			{
				xtype : 'hiddenfield',
				name : 'otLongDayRuleId'
			},
			{
				xtype : 'hiddenfield',
				name : 'otLongDayRuleDetailId'
			},
			{
				columnWidth : .07,
				xtype : 'customnumberfield',
				hideTrigger : true,
				minValue : 0,
				value : 0,
				maxValue : 99,
				value : 0,
				decimalPrecision : 0,
				name : 'intervals'
			}, {
				columnWidth : .07,
				xtype : 'customnumberfield',
				hideTrigger : true,
				minValue : 0,
				value : 0,
				maxValue : 9999,
				value : 0,
				decimalPrecision : 0,
				name : 'lengthInMinutes'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day5TypeCombo1',
				name : 'day5Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day5PenaltyCombo1',
				name : 'day5Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day6TypeCombo1',
				name : 'day6Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day6PenaltyCombo1',
				name : 'day6Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day7TypeCombo1',
				name : 'day7Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day7PenaltyCombo1',
				name : 'day7Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'holidayTypeCombo1',
				name : 'holidayType'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'holidayPenaltyCombo1',
				name : 'holidayPenalty'
			}

			]
		},
		/* end of third row */
		/* fourth row */
		{
			xtype : 'form',
			border : false,
			reference : 'bandNumber3Form',
			defaults : {
				padding : '5 0 0 10'
			},
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [ {
				columnWidth : .04,
				padding : '5 0 0 0',
				xtype : 'label',
				text : '3'
			}, {
				xtype : 'hiddenfield',
				name : 'bandNumber',
				value : '3'
			},
			{
				xtype : 'hiddenfield',
				name : 'otLongDayRuleId'
			},
			{
				xtype : 'hiddenfield',
				name : 'otLongDayRuleDetailId'
			},
			{
				columnWidth : .07,
				xtype : 'customnumberfield',
				hideTrigger : true,
				minValue : 0,
				value : 0,
				maxValue : 99,
				maxLength : 5,
				decimalPrecision : 0,
				name : 'intervals'
			}, {
				columnWidth : .07,
				xtype : 'customnumberfield',
				hideTrigger : true,
				minValue : 0,
				value : 0,
				maxValue : 9999,
				decimalPrecision : 0,
				name : 'lengthInMinutes',
				value : '0'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day5TypeCombo2',
				name : 'day5Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day5PenaltyCombo2',
				name : 'day5Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day6TypeCombo2',
				name : 'day6Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day6PenaltyCombo2',
				name : 'day6Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'day7TypeCombo2',
				name : 'day7Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'day7PenaltyCombo2',
				name : 'day7Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'daytype'
			    },
				reference : 'holidayTypeCombo2',
				name : 'holidayType'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection :true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				store: {
			        type: 'longDayPenalty'
			    },
				reference : 'holidayPenaltyCombo2',
				name : 'holidayPenalty'
			}

			]
		} ]
	},
	/* end of fourth row */
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 10',
		items : [ {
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
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			submitValue : false,
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	} ]

});