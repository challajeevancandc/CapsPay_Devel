/**
 * OT rule assignment form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'rules-otruleassignmentform',
	bodyPadding : '10 10 10 10',
	autoScroll : true,
	isDuplicateBtn : false,
	defaults : {
		labelWidth : 150
	},
	items : [ {
		xtype : 'customcombo',
		fieldLabel : 'Union Local',
		width : '40%',
//		bind : {
//			store : '{unionLocalList}'
//		},
		name : 'unionId'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Schedule',
		width : '40%',
//		bind : {
//			store : '{scheduleList}'
//		},
		name : 'idschedule'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Occ Code',
		anchor : '40%',
//		bind : {
//			store : '{occCodeList}'
//		},
		name : 'idscheduleoccupation'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Budget',
		anchor : '40%',
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
		bind : {
			store : '{budgetList}'
		},
		// listConfig : {
		// minWidth : 200
		// },
		name : 'budget'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Special Rule',
		anchor : '40%',
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
		listConfig : {
			minWidth : 250
		},
		bind : {
			store : '{specialRuleList}'
		},
		name : 'projectSpecialRule'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Work State',
		anchor : '30%',
		bind : {
			store : '{stateList}'
		},
		listConfig : {
			minWidth : 200
		},
		valueField : 'state',
		displayField : 'name',
		queryMode : 'local',
		name : 'workState'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Project Category',
		anchor : '30%',
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
		// listConfig : {
		// minWidth : 250
		// },
		bind : {
			store : '{projectCategoryList}'
		},
		name : 'projectCategory'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Work Zone',
		anchor : '30%',
//		bind : {
//			store : '{workZoneList}'
//		},
		name : 'WorkZone'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Prod',
		anchor : '30%',
		valueField : 'prodValue',
		displayField : 'prodValue',
		queryMode : 'local',
		// listConfig : {
		// minWidth : 200
		// },
		bind : {
			store : '{prodList}'
		},
		name : 'prod'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Holiday',
		anchor : '40%',
		bind : {
			store : '{holidayList}'
		},
		listConfig : {
			minWidth : 300
		},
		queryMode : 'local',
		forceSelection : true,
		valueField : 'holidayCode',
		displayField : 'holidayCode',
		reference : 'holidayNameCmb',
		name : 'holidayCode',
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Number of Days Worked',
		allowDecimals : false,
		hideTrigger : true,
		anchor : '30%',
		minValue : 0,
		name : 'numberOfDaysWorked'
	}, {
		xtype : 'fieldcontainer',
		fieldLabel : 'Day Type',
		width : '100%',
		layout : {
			type : 'hbox'
		},
		items : [ {
			xtype : 'customcombo',
//			bind : {
//				store : '{dayTypeList}'
//			},
			width : '30%',
			name : 'dayType'
		}, {
			xtype : 'customcombo',
			padding : '0 0 0 20',
//			bind : {
//				store : '{dayNumberList}'
//			},
			width : '30%',
			name : 'dayType'
		} ]
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Day Number',
		anchor : '40%',
		valueField : 'dayNumber',
		displayField : 'description',
		queryMode : 'local',
		forceSelection : true,
		// listConfig : {
		// minWidth : 300
		// },
		bind : {
			store : '{dayNumberList}'
		},
		name : 'dayNumber'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Day of Week',
		anchor : '40%',
		valueField : 'dayOfWeek',
		displayField : 'dayOfWeekDescription',
		queryMode : 'local',
		forceSelection : true,
		// listConfig : {
		// minWidth : 200
		// },
		bind : {
			store : '{dayOfWeekComboList}'
		},
		name : 'dayOfWeek'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Rule Name',
		anchor : '40%',
		valueField : 'id',
		displayField : 'ruleName',
		queryMode : 'local',
		forceSelection : true,
		bind : {
			store : '{otRulesComboList}'
		},
		listConfig : {
			minWidth : 400
		},
		name : 'ruleName'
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