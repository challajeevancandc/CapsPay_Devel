/**
 * overtime long day form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRuleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-otlongdayruleform',
	bodyPadding : '20 0 20 0',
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
		xtype : 'fieldset',
		border : '0 0 1 0',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Long Day Rule Name',
			maxWidth : 625,
			allowBlank : false,
			maxLength : 45,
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
		} ]
	}, {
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
//			width : '50%',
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
	/* first row */
	{
		xtype : 'fieldset',
		border : '0 0 0 0',
		items : [ {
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
				text : '1'
			}, {
				xtype : 'hiddenfield',
				name : 'bandNum',
				value : '1'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 5,
				name : 'intervals'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 7,
				name : 'lengthMins',
				value : '0'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day5Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day5Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day6Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day6Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day7Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day7Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'holType'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'holPenalty'
			}

			]
		},
		/* end of second row */

		/* third row */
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
				text : '2'
			}, {
				xtype : 'hiddenfield',
				name : 'bandNum',
				value : '2'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 5,
				name : 'intervals'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 7,
				name : 'lengthMins',
				value : '0'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day5Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day5Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day6Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day6Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day7Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day7Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'holType'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'holPenalty'
			}

			]
		},
		/* end of third row */
		/* fourth row */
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
				text : '3'
			}, {
				xtype : 'hiddenfield',
				name : 'bandNum',
				value : '3'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 5,
				name : 'intervals'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 7,
				name : 'lengthMins',
				value : '0'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day5Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day5Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day6Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day6Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'day7Type'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'day7Penalty'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{dayTypeList}'
				},
				name : 'holType'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{longDayPenaltyList}'
				},
				name : 'holPenalty'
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
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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