/**
 * Meal Penalty rule assignment form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.mpruleassignment.MPRuleAssignmentForm', {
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
			}

			]
		}, {
			columnWidth : .4,
			padding : '0 0 0 20',
			xtype : 'customtextarea',
			height : 100,
			name : 'Description'
		} ]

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
		fieldLabel : 'MP Penalty Rule',
		anchor : '40%',
		bind : {
			store : '{mealPenaltyRulesList}'
		},
		name : 'MpName'
	} ]
});