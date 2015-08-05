/**
 * This is contract union form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'setup-mincallsetupform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	layout : 'anchor',
	defaults : {
		xtype : 'customtextfield',
		labelWidth : 150,
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'idhgRVRuleAssignment',
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		xtype : 'combo',
		fieldLabel : 'Union Local',
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		maxWidth : 300,
		bind : {
			store : '{unionLocalList}'
		},
		name : 'unionId'
	}, {
		xtype : 'combo',
		fieldLabel : 'Schedule',
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		maxWidth : 300,
		bind : {
			store : '{scheduleList}'
		},
		name : 'schedule'
	}, {
		xtype : 'combo',
		fieldLabel : 'Occ Code',
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		maxWidth : 400,
		listConfig : {
			minWidth : 300
		},
		bind : {
			store : '{occCodeList}'
		},
		name : 'occCode'
	}, {
		xtype : 'combo',
		fieldLabel : 'Budget',
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
		maxWidth : 300,
		bind : {
			store : '{budgetList}'
		},
//		listConfig : {
//			minWidth : 200
//		},
		name : 'budget'
	}, {
		xtype : 'combo',
		fieldLabel : 'Special Rule',
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
		maxWidth : 400,
		listConfig : {
			minWidth : 250
		},
		bind : {
			store : '{specialRuleList}'
		},
		name : 'specialRule'
	}, {
		xtype : 'combo',
		fieldLabel : 'Project Category',
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
		maxWidth : 400,
//		listConfig : {
//			minWidth : 250
//		},
		bind : {
			store : '{projectCategoryList}'
		},
		name : 'projectCategory'
	}, {
		xtype : 'combo',
		fieldLabel : 'Work Zone',
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		maxWidth : 400,
		listConfig : {
			minWidth : 300
		},
		bind : {
			store : '{workZoneList}'
		},
		name : 'workZone'
	}, {
		xtype : 'combo',
		fieldLabel : 'Prod',
		valueField : 'prodValue',
		displayField : 'prodValue',
		queryMode : 'local',
		maxWidth : 400,
//		listConfig : {
//			minWidth : 200
//		},
		bind : {
			store : '{prodList}'
		},
		name : 'prod'
	}, {
		xtype : 'combo',
		fieldLabel : 'Day Type',
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		maxWidth : 300,
		bind : {
			store : '{dayTypeList}'
		},
		name : 'dayType'
	}, {
		xtype : 'combo',
		fieldLabel : 'Day Number',
		bind : {
			store : '{dayNumberList}'
	    },
	    valueField : 'dayNumber',
	    displayField : 'description',
		queryMode : 'local',
		forceSelection : true,
		maxWidth : 400,
//		listConfig : {
//			minWidth : 300
//		},
		name : 'dayNumber'
	}, {
		xtype : 'combo',
		fieldLabel : 'Day of Week',
		valueField : 'dayOfWeek',
		displayField : 'dayOfWeekDescription',
		queryMode : 'local',
		forceSelection : true,
		maxWidth : 400,
//		listConfig : {
//			minWidth : 200
//		},
		bind : {
			store : '{dayOfWeekList}'
		},
		name : 'dayOfWeek'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Number Of Days Worked',
		allowDecimals : false,
		maxWidth : 200,
		maxLength : 1,
		maxValue : 7,
		minValue : 0,
		allowBlank : false,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		name : 'numberOfDaysWorked'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Min Call Hours',
		maxWidth : 300,
		maxLength : 5,
		maxValue : 99,
		minValue : 0,
		allowBlank : false,
		decimalPrecision : 2,
		name : 'minCallHours'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			labelWidth : 150,
			width : '50%'
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'RPV Min Call Hours',
			maxWidth : 300,
			maxLength : 6,
			maxValue : 99,
			minValue : 0,
			decimalPrecision : 2,
			allowBlank : false,
			name : 'rpvMinCallHours'
		}, {
			xtype : 'numberfield',
			fieldLabel : 'RPV Min Call Mult(100 = 1x)',
			allowDecimals : false,
			margin : '0 0 0 20',
			labelWidth : 180,
			maxWidth : 300,
			maxLength : 4,
			minValue : 0,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			allowBlank : false,
			name : 'rpvMinCallMult'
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
	}

	]
});