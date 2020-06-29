Ext.define('CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignmentForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-sohruleassignmentform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	isDuplicateBtn : false,
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [{
		xtype : 'hiddenfield',
		fieldLabel : 'SOH Rule Assignment Id',
		name : 'sohRuleAssignmentId',
		anchor : '70%'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount',
		anchor : '70%'
	}, {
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
		listConfig : {
			minWidth : 300
		},
		valueField : 'contractUnionScheduleOccupationId',
		displayField : 'occupationCode',
		tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{occupationCode} - {description}', '</div>', '</tpl>'),
		queryMode : 'local',
		name : 'contractUnionScheduleOccupationId'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		allowBlank : false,
		queryMode : 'local',
		displayField : 'ruleName',
		reference : 'sohRuleCmb',
		valueField : 'sohRuleId',
		fieldLabel : 'Rule Name',
		anchor : '100%',
		maxWidth : 495,
		forceSelection : true,
		bind : {
			store : '{sohRulesComboList}'
		},
		listConfig : {
			minWidth : 400
		},
		name : 'sohRuleId'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		allowBlank : false,
		fieldLabel : 'Location',
		bind : {
			store : '{location}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 400,
		value : 'NY',
		valueField : 'locationCode',
		displayField : 'locationCode',
		queryMode : 'local',
		name : 'workState'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 150,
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