/**
 * Meal Penalty rule assignment form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'rules-mpruleassignmentform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn : false,
	defaults : {
		labelWidth : 110
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [ {
		xtype : 'container',
		layout : 'column',
		items : [ {
			columnWidth : .4,
			maxWidth : 320,
			xtype : 'container',
			defaults : {
				labelWidth : 110
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				width : '40%',
				maxWidth : 300,
//				bind : {
//					store : '{unionLocalList}'
//				},
				name : 'unionId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				width : '40%',
				maxWidth : 300,
//				bind : {
//					store : '{scheduleList}'
//				},
				name : 'idschedule'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occ Code',
				anchor : '40%',
				maxWidth : 300,
//				bind : {
//					store : '{occCodeList}'
//				},
				name : 'idscheduleoccupation'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Budget',
				anchor : '40%',
				maxWidth : 300,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{budgetList}'
				},
//				listConfig : {
//					minWidth : 200
//				},
				name : 'budget'
			}

			]
		}, {
			columnWidth : .4,
			padding : '0 0 0 10',
			xtype : 'customtextarea',
			height : 100,
			name : 'description'
		} ]

	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Special Rule',
		anchor : '40%',
		maxWidth : 300,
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
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Work State',
		anchor : '30%',
		maxWidth : 300,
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
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Project Category',
		anchor : '30%',
		maxWidth : 300,
		valueField : 'value',
		displayField : 'value',
		queryMode : 'local',
		forceSelection : true,
//		listConfig : {
//			minWidth : 250
//		},
		bind : {
			store : '{projectCategoryList}'
		},
		name : 'projectCategory'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Work Zone',
		anchor : '30%',
		maxWidth : 300,
//		bind : {
//			store : '{workZoneList}'
//		},
		name : 'workZone'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Prod',
		anchor : '30%',
		maxWidth : 200,
		valueField : 'prodValue',
		displayField : 'prodValue',
		queryMode : 'local',
//		listConfig : {
//			minWidth : 200
//		},
		bind : {
			store : '{prodComboList}'
		},
		name : 'prod'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'MP Penalty Rule',
		anchor : '40%',
		valueField : 'id',
		displayField : 'mpName',
		queryMode : 'local',
		forceSelection : true,
		bind : {
			store : '{mpRulesComboList}'
		},
		listConfig : {
			minWidth : 400
		},
		name : 'mpName'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 110,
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