/**
 * This is PayTypeMapping form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'system-paytypemappingform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	defaults : {
		xtype : 'combo',
		selectOnFocus : true,
		layout : 'anchor'//,
	//maxWidth :400,
	//labelWidth:150
	},
	fieldDefaults : {
		// msgTarget: 'side',
		maxWidth : 500,
		anchor : '100%',
		labelWidth : 200,
		labelSeparator : ''
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'PayTypeMappingId',
		name : 'grossMappingId',
		hidden : true,
		width : '50%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */

	{
		fieldLabel : 'Htg Pay Code',
		allowBlank : false,
		bind : {
			store : '{htgPayCodeComboList}'
		},
		valueField : 'workStatus',
		displayField : 'workStatusDescription',
		queryMode : 'local',
		forceSelection : true,
		//anchor:'40%',
		//maxLength:20,
		name : 'htgPayCode'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Work Status',
		bind : {
			store : '{WorkStatusListByDistinctStatus}'
		},

		valueField : 'workStatusDescription',
		displayField : 'workStatusDescription',
		queryMode : 'local',
		forceSelection : true,
		maxWidth : 350,
		name : 'workStatusDescription',
		reference : 'workStatusDescCmb',
		listeners : {
			select : 'onWorkStatusSelect'
		}
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Multiplier',
		allowBlank : false,
		//anchor:'25%',
		maxWidth : 250,
		hideTrigger : true,
		maxLength : 5,
		name : 'multiplier'
	}, {

		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Day Number',
		bind : {
			store : '{dayNumberComboList}'
		},
		valueField : 'dayNumber',
		displayField : 'description',
		queryMode : 'local',
		maxWidth : 350,
		name : 'dayNumber'
	
	}, {

		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Contract Name',
		hidden : false,
		reference : 'contractNameCmb',
		bind : {
			store : '{contractList}'
		},
		listConfig : {
			minWidth : 350
		},
		maxWidth : 400,
	/*	allowBlank : false,*/
		forceSelection : true,
		valueField : 'contractId',
		displayField : 'contractName',
		queryMode : 'local',
		name : 'contractId',
		reference : 'contractNameCmb',
		listeners : {
			select : 'onContractSelect'
		}
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Union Local',
		maxWidth : 350,
		bind : {
			store : '{contractUnionComboListByContractId}'
		},
		valueField : 'contractUnionId',
		displayField : 'unionId',
		queryMode : 'local',
		forceSelection : true,
		name : 'contractUnionId',
		reference : 'contractUnoinLocalCmb',
		listeners : {
			select : 'onContractUnionLocalSelect'
		}
	}, {
		fieldLabel : 'Schedule',
		maxWidth : 350,
		bind : {
			store : '{contractUnionScheduleComboListByUnionId}'
		},
		valueField : 'contractUnionScheduleId',
		displayField : 'scheduleCode',
		queryMode : 'local',
		forceSelection : true,
		name : 'contractUnionScheduleId',
		reference : 'contractUnoinScheduleCmb',
		listeners : {
			select : 'onContractUnionLocalScheduleSelect'
		}
	}, {
		fieldLabel : 'Occ Code',
		maxWidth : 400,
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
		forceSelection : true,
		reference : 'contractUnoinScheduleOccupationCmb',
		name : 'contractUnionScheduleOccupationId'
	}, {
		fieldLabel : 'Include Gold Hrs in Weekly Gty',
		//anchor:'30%',
		bind : {
			store : '{includeGoldHrsInWeeklyGtyList}'
		},
		valueField : 'includeGoldHrsInWeeklyGty',
		displayField : 'description',
		queryMode : 'local',
		forceSelection : true,
		name : 'includeGoldHrsInWeeklyGty'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Sort Order',
		// anchor:'22%',
		maxWidth : 250,
		allowBlank : false,
		hideTrigger : true,
		maxLength : 5,
		name : 'sortOrder'
	}, {
		xtype : 'customtextfield',
		hideTrigger : true,
		fieldLabel : 'A/M Pay Type Code',
		allowBlank : false,
		maxWidth : 250,
		maxLength : 5,
		name : 'payTypeCode'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts : {
			labelSeparator : ''
		},
		items : [ {
			xtype : 'displayfield',
			labelWidth : 200,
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