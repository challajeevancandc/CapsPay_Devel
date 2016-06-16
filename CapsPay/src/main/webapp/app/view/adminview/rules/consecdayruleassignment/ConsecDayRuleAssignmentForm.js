/**
 * Admin's rules - Consec Day Rule Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignmentForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-consecdayruleassignmentform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 130
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : ' Consec Day Rule Assignment Id',
		hidden : true,
		name : 'consecutiveDayRuleAssignmentId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		margin : '0 0 0 0',
		layout : 'hbox',
		items : [ {
			xtype : 'container',
			anchor : '100%',
			layout : 'anchor',
			defaults : {
				labelWidth : 130
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				bind : {
					store : '{contractUnionComboListByContractId}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'contractUnionId',
				displayField : 'unionId',
				queryMode : 'local',
				name : 'contractUnionId',
				reference : 'contractUnoinLocalCmb',
				listeners : {
					select : 'onContractUnionLocalSelect',
					blur : 'onContractUnionLocalBlur'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				maxWidth : 400,
				bind : {
					store : '{contractUnionScheduleComboListByUnionId}'
				},
				valueField : 'contractUnionScheduleId',
				displayField : 'scheduleCode',
				queryMode : 'local',
				name : 'contractUnionScheduleId',
				reference : 'contractUnoinScheduleCmb',
				listeners : {
					select : 'onContractUnionLocalScheduleSelect',
					blur : 'onContractUnionLocalScheduleBlur'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occ Code',
				maxWidth : 400,
				reference : 'scheduleOccupationCmb',
				bind : {
					store : '{contractUnionScheduleOccupationComboListByScheduleId}'
				},
				valueField : 'contractUnionScheduleOccupationId',
				displayField : 'occupationCode',
				tpl: Ext.create('Ext.XTemplate',
		                  '<tpl for=".">',
		                   '<div class="x-boundlist-item">',
		                     '{occupationCode} - {description}',
		                   '</div>',
		                  '</tpl>'
				),
				queryMode : 'local',
				name : 'contractUnionScheduleOccupationId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Budget',
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				maxWidth : 300,
				bind : {
					store : '{budgetList}'
				},
				name : 'budgetTypeId',
				reference : 'budgetCmb'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'lookupId',
				fieldLabel : 'Special Rule',
				reference : 'specialRuleCmb',
				anchor : '100%',
				maxWidth : 300,
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{specialRuleComboList}'
				},
				name : 'projectSpecialRuleId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Project Category',
				anchor : '30%',
				reference : 'projectCategoryCmb',
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				maxWidth : 300,
				bind : {
					store : '{projectCategoryComboList}'
				},
				name : 'projectCategoryId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Work Zone',
				maxWidth : 400,
				bind : {
					store : '{workZoneComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				valueField : 'workZone',
				displayField : 'workZone',
				queryMode : 'local',
				name : 'workZone',
				reference : 'workZoneCmb'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Prod',
				anchor : '30%',
				maxWidth : 200,
				valueField : 'prodValue',
				displayField : 'prodValue',
				queryMode : 'local',
//				listConfig : {
//					minWidth : 200
//				},
				bind : {
					store : '{prodComboList}'
				},
				name : 'prod'
			} ]
		}, {
			xtype : 'customtextarea',
			width : '65%',
			maxWidth : 350,
			height : 100,
			margin : '0 0 0 10px',
			name : 'consecutiveDayRuleName',
			reference : 'dspDescription',
			editable : false
		}

		]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Day Type',
			valueField : 'workStatus',
			displayField : 'workStatusDescription',
			queryMode : 'local',
			maxWidth : 325,
			reference : 'dayTypeCmb',
			bind : {
				store : '{dayTypeComboList}'
			},
			listConfig : {
				minWidth : 250
			},
			name : 'dayType',
			listeners : {
				change : 'onDayTypeSelect'
			}
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			queryMode : 'local',
			displayField : 'workStatusDescription',
			valueField : 'workStatusDescription',
			reference : 'workStatusDescriptionCmb',
			padding : '0 0 0 20',
			bind : {
				store : '{dayTypeStatusComboList}'
			},
			width : '30%',
			width : 150,
			name : 'workStatusDescription'
		} ]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		queryMode : 'local',
		displayField : 'description',
		valueField : 'dayNumber',
		fieldLabel : 'Day Number',
		anchor : '40%',
		maxWidth : 305,
		bind : {
			store : '{dayNumberComboList}'
		},
		name : 'dayNumber'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		queryMode : 'local',
		displayField : 'dayOfWeekDescription',
		valueField : 'dayOfWeek',
		fieldLabel : 'Day of Week',
		anchor : '40%',
		maxWidth : 305,
		bind : {
			store : '{dayOfWeekComboList}'
		},
		name : 'dayOfWeek'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		forceSelection : true,
		fieldLabel : 'Consec Day Rule',
		width : '40%',
		maxWidth : 305,
		allowBlank : false,
		valueField : 'consecutiveDayRuleId',
		displayField : 'consecutiveDayRuleName',
		reference : 'ConsecDayRuleCmb',
		queryMode : 'local',
		listConfig : {
			minWidth : 300
		},
		bind : {
			store : '{consecDayRulesList}'
		},
		name : 'consecutiveDayRuleId',
		listeners : {
			change : 'onConsecutiveDayRuleSelect'
		}
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 130,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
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