/**
 * Admin's rules - Consec Day Rule Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-mpruleassignmentform',
	bodyPadding : '5 0 5 10',
	isDuplicateBtn : false,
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
		fieldLabel : ' Meal Penalty AssignmentId',
		hidden : true,
		name : 'mealPenaltyAssignmentId',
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
		items : [{
			xtype : 'container',
			anchor : '100%',
			layout : 'anchor',
			defaults : {
				labelWidth : 130
			},
			items : [{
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
				tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{occupationCode} - {description}', '</div>', '</tpl>'),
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
				anchor : '100%',
				maxWidth : 300,
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{specialRuleComboList}'
				},
				name : 'projectSpecialRuleId',
				reference : 'projectSpecialRuleCmb'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Work State',
				maxWidth : 400,
				bind : {
					store : '{stateList}'
				},
				listConfig : {
					minWidth : 300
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
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				maxWidth : 300,
				bind : {
					store : '{projectCategoryComboList}'
				},
				name : 'projectCategoryId',
				reference : 'projectCategoryCmb'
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
				// listConfig : {
				// minWidth : 200
				// },
				bind : {
					store : '{prodComboList}'
				},
				name : 'prod'
			}]
		}, {
            xtype : 'container',

            layout : 'anchor',
            items : [{
                xtype: 'customtextarea',
                width: '100%',
                maxWidth: 350,
                height: 100,
                margin: '0 0 0 10px',
                name: 'description',
                reference: 'dspDescription',
                submitValue: false,
                editable: false
            }, {
                xtype: 'checkbox',
                fieldLabel: '111 MP Approved',
                labelWidth: 110,
                inputValue: 1,
                uncheckedValue: 0,
                margin: '13 0 0 15',
                width: '30%',
                maxWidth: 110,
                name: 'is111MpApproved',
            }]
        }
		]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		forceSelection : true,
		fieldLabel : 'Meal Penalty Rule',
		width : '40%',
		maxWidth : 305,
		allowBlank : false,
		valueField : 'mpRuleId',
		displayField : 'mpName',
		reference : 'mpRuleCmb',
		queryMode : 'local',
		listConfig : {
			minWidth : 400
		},
		bind : {
			store : '{mpRulesComboList}'
		},
		name : 'mpRuleId',
		listeners : {
			change : 'onMpRuleSelect'
		}
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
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
		}]
	}]
});