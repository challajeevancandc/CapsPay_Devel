/**
 * OT rule assignment form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.otruleassignment.OTRuleAssignmentForm', {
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
		bind : {
			store : '{unionLocalList}'
		},
		name : 'UnionId'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Schedule',
		width : '40%',
		bind : {
			store : '{scheduleList}'
		},
		name : 'Schedule'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Occ Code',
		anchor : '40%',
		bind : {
			store : '{occCodeList}'
		},
		name : 'OccCode'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Budget',
		anchor : '40%',
		bind : {
			store : '{budgetList}'
		},
		name : 'Budget'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Special Rule',
		anchor : '40%',
		bind : {
			store : '{specialRuleList}'
		},
		name : 'SpecialRule'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Work State',
		anchor : '30%',
		bind : {
			store : '{workStateList}'
		},
		name : 'WorkState'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Project Category',
		anchor : '30%',
		bind : {
			store : '{projectCategoryList}'
		},
		name : 'Category'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Work Zone',
		anchor : '30%',
		bind : {
			store : '{workZoneList}'
		},
		name : 'WorkZone'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Prod',
		anchor : '30%',
		bind : {
			store : '{prodList}'
		},
		name : 'Prod'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Holiday',
		anchor : '40%',
		bind : {
			store : '{holidayList}'
		},
		name : 'HolidayCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Number of Days Worked',
		allowDecimals : false,
		hideTrigger : true,
		anchor : '30%',
		minValue : 0,
		name : 'NoOfDaysWorked'
	}, {
		xtype : 'fieldcontainer',
		fieldLabel : 'Day Type',
		width : '100%',
		layout : {
			type : 'hbox'
		},
		items : [ {
			xtype : 'customcombo',
			bind : {
				store : '{dayTypeList}'
			},
			width : '30%',
			name : 'DayType'
		}, {
			xtype : 'customcombo',
			padding : '0 0 0 20',
			bind : {
				store : '{dayNumberList}'
			},
			width : '30%',
			name : 'DayOfWeek'
		} ]
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Day Number',
		anchor : '40%',
		bind : {
			store : '{dayNumberList}'
		},
		name : 'DayNumber'
	} ]
});