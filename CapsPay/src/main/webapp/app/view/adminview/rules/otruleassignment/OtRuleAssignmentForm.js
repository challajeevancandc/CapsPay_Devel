Ext.define('CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-otruleassignmentform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	isDuplicateBtn : false,
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [{
		xtype : 'customtextfield',
		fieldLabel : 'otRuleAssignment Id',
		hidden : true,
		name : 'otRuleAssignmentId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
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
		fieldLabel : 'Budget',
		bind : {
			store : '{budgetList}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 400,
		valueField : 'lookupId',
		displayField : 'value',
		queryMode : 'local',
		name : 'budgetTypeId',
		reference : 'budgetCmb'
	}, {
        xtype : 'fieldcontainer',
        width : '100%',
        layout : {
            type : 'hbox'
        },
        items : [{
            xtype : 'combo',
            selectOnFocus : true,
            queryMode : 'local',
            displayField : 'value',
            valueField : 'lookupId',
            fieldLabel : 'Special Rule',
            anchor : '100%',
            maxWidth : 325,
            listConfig : {
                minWidth : 250
            },
            bind : {
                store : '{specialRuleComboList}'
            },
            name : 'projectSpecialRuleId',
            reference : 'projectSpecialRuleCmb'
        }, {
            xtype : 'checkbox',
            fieldLabel : '111 Line Producer OT Approved',
            labelWidth : 190,
            inputValue : 1,
            uncheckedValue : 0,
            margin : '0 0 0 15',
            width : '30%',
            maxWidth : 150,
            name : 'is111LineProducerOtApproved'
        }]
    }, {
		xtype : 'combo',
		selectOnFocus : true,
		queryMode : 'local',
		displayField : 'name',
		valueField : 'state',
		fieldLabel : 'Work State',
		anchor : '100%',
		maxWidth : 325,
		bind : {
			store : '{stateList}'
		},
		listConfig : {
			minWidth : 200
		},
		name : 'workState'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Project Category',
		anchor : '100%',
		valueField : 'lookupId',
		displayField : 'value',
		queryMode : 'local',
		maxWidth : 325,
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
		anchor : '100%',
		valueField : 'prodValue',
		displayField : 'prodValue',
		queryMode : 'local',
		maxWidth : 325,
		bind : {
			store : '{prodComboList}'
		},
		name : 'prod'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Holiday',
		anchor : '100%',
		maxWidth : 325,
		bind : {
			store : '{holidayComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		queryMode : 'local',
		valueField : 'holidayCode',
		displayField : 'holidayCode',
		reference : 'holidayNameCmb',
		name : 'holidayCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Number of Days Worked',
		allowDecimals : false,
		hideTrigger : true,
		anchor : '30%',
		minValue : 0,
		maxWidth : 200,
		maxLength : 1,
		name : 'numberOfDaysWorked'
	}, {
		xtype : 'fieldcontainer',
		width : '100%',
		layout : {
			type : 'hbox'
		},
		items : [{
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
		}]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		queryMode : 'local',
		displayField : 'description',
		valueField : 'dayNumber',
		fieldLabel : 'Day Number',
		anchor : '100%',
		maxWidth : 325,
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
		anchor : '100%',
		maxWidth : 325,
		bind : {
			store : '{dayOfWeekComboList}'
		},
		name : 'dayOfWeek'
	},{
		xtype : 'combo',
		selectOnFocus : true,
		queryMode : 'local',
		displayField : 'hourlyPayRateDescription',
		valueField : 'hourlyPayRateCode',
		fieldLabel : 'Hourly Pay Rate',
		anchor : '100%',
		maxWidth : 495,
		bind : {
			store : '{hourlyPayRateComboList}'
		},
		name : 'hourlyPayRate'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		allowBlank : false,
		queryMode : 'local',
		displayField : 'otRuleName',
		reference : 'otRuleCmb',
		valueField : 'otRuleId',
		fieldLabel : 'Rule Name',
		anchor : '100%',
		maxWidth : 495,
		forceSelection : true,
		bind : {
			store : '{otRulesComboList}'
		},
		listConfig : {
			minWidth : 400
		},
		name : 'otRuleId'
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
			margin : '0 0 0 0',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]
});