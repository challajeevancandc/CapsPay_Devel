/**
 * overtime long day form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRuleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-otlongdayruleform',
	bodyPadding : '10 10 10 10',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customtextfield',
		fieldLabel : 'Long Day Rule Name',
		style : 'width:40% !important',
		labelWidth : 130,
		allowBlank:false,
		maxLength : 45,
		name : 'longDayName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		style : 'width:60% !important',
		labelWidth : 130,
		allowBlank:false,
		maxLength : 255,
		name : 'description'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Active',
		labelWidth : 130,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isActive'
	}, {

		xtype : 'fieldcontainer',
		componentCls : 'fieldMarginCls',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		defaults : {
			labelAlign : 'top',
			labelSeparator : '',
			padding : '0 0 0 10'
		},

		items : [ {
			xtype : 'numberfield',
			hideTrigger : true,
			fieldLabel : 'Num Hours',
			labelWidth : 30,
			padding : '0 0 0 5',
			width : '10%',
			name : 'numberOfHours'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Elapsed',
			width : '10%',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'elapsedHours'
		}, {
			xtype : 'numberfield',
			hideTrigger : true,
			fieldLabel : 'Penalty Hours',
			width : '10%',
			name : 'penaltyStartHours'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Include Travel',
			width : '10%',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'includeTravel'
		}, {
			xtype : 'checkbox',
			width : '30%',
			fieldLabel : 'Replace Hours After Penalty',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'replaceHoursAfterPenalty'
		} ]
	}, {
		xtype : 'fieldcontainer',
		fieldLabel : 'Effective Date',
		labelWidth : 130,
		layout : 'hbox',
		defaults : {
			padding : '0 0 0 10'
		},
		items : [ {
			xtype : 'datefield',
			width : '15%',
			padding : '0 0 0 0',
			name : 'effectiveDate'
		}, {
			xtype : 'combo',
			width : '15%',
			// padding:'0 0 0 10',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			name : 'effectiveDate'
		} ]
	},
	/* first row */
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
			xtype:'hiddenfield',
			name:'bandNum',
			value:'1'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 5,
			name:'intervals'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 7,
			name:'lengthMins',
			value : '0'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day5Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day5Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day6Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day6Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day7Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day7Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'holType'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'holPenalty'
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
			xtype:'hiddenfield',
			name:'bandNum',
			value:'2'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 5,
			name:'intervals'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 7,
			name:'lengthMins',
			value : '0'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day5Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day5Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day6Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day6Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day7Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day7Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'holType'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'holPenalty'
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
			xtype:'hiddenfield',
			name:'bandNum',
			value:'3'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 5,
			name:'intervals'
		}, {
			columnWidth : .07,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 7,
			name:'lengthMins',
			value : '0'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day5Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day5Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day6Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day6Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'day7Type'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'day7Penalty'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{dayTypeList}'
			},
			name:'holType'
		}, {
			columnWidth : .07,
			xtype : 'combo',
			valueField : 'value',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{longDayPenaltyList}'
			},
			name:'holPenalty'
		}

		]
	},
	/* end of fourth row */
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