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
	bodyPadding : '10 10 10 10',
	autoScroll : true,
	isDuplicateBtn : false,
	defaults : {
		labelWidth : 110
	},
	items : [ {
		xtype : 'container',
		layout : 'column',
		items : [ {
			columnWidth : .4,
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
				xtype : 'customcombo',
				fieldLabel : 'Union Local',
				width : '40%',
//				bind : {
//					store : '{unionLocalList}'
//				},
				name : 'unionId'
			}, {
				xtype : 'customcombo',
				fieldLabel : 'Schedule',
				width : '40%',
//				bind : {
//					store : '{scheduleList}'
//				},
				name : 'idschedule'
			}, {
				xtype : 'customcombo',
				fieldLabel : 'Occ Code',
				anchor : '40%',
//				bind : {
//					store : '{occCodeList}'
//				},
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
//				listConfig : {
//					minWidth : 200
//				},
				name : 'budget'
			}

			]
		}, {
			columnWidth : .4,
			padding : '0 0 0 20',
			xtype : 'customtextarea',
			height : 100,
			name : 'description'
		} ]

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
//		listConfig : {
//			minWidth : 250
//		},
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
		name : 'workZone'
	}, {
		xtype : 'customcombo',
		fieldLabel : 'Prod',
		anchor : '30%',
		valueField : 'prodValue',
		displayField : 'prodValue',
		queryMode : 'local',
//		listConfig : {
//			minWidth : 200
//		},
		bind : {
			store : '{prodList}'
		},
		name : 'prod'
	}, {
		xtype : 'customcombo',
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
	}]
});