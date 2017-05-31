/**
 * setup-contracts form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracts.ContractsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-contractsform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	/*
	 * layout : { type : 'anchor', align : 'stretch', pack : 'start' },
	 */
	layout : 'anchor',
	fieldDefaults : {
		labelWidth : 180,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'ContractId',
		hidden : true,
		reference : 'txtContractId',
		name : 'contractId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Contract Name',
		maxLength : 128,
		allowBlank : false,
		vtype : 'spaceNotAllowed',
		name : 'contractName',
		reference : 'contractName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
		name : 'description',
		vtype : 'spaceNotAllowed',
		reference : 'description'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Active',
		name : 'isActive',
		reference : 'activeField',
		inputValue : 1,
		uncheckedValue : 0
	}, {
		xtype : 'panel',
		layout : 'column',
		defaults : {
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0
		},
		border : false,
		items : [{
			columnWidth : .5,
			xtype : 'container',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 180,
				xtype : 'checkbox',
				maxWidth : 400,
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				bind : {
					store : '{contractTypeComboList}'
				},
				valueField : 'lookupId',
				displayField : 'value',
				listConfig : {
					minWidth : 300
				},
				queryMode : 'local',
				fieldLabel : 'Contract Type',
				forceSelection : true,
				allowBlank : false,
				name : 'contractTypeId',
				reference : 'contractTypeCmb'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				bind : {
					store : '{timeRoundingDayMinsComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				queryMode : 'local',
				valueField : 'value',
				displayField : 'description',
				fieldLabel : 'Time Rounding Day Mins',
				forceSelection : true,
				allowBlank : false,
				name : 'timeRoundingDayMins'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				bind : {
					store : '{timeRoundingDayMinsComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				queryMode : 'local',
				valueField : 'value',
				displayField : 'description',
				fieldLabel : 'Time Rounding Punch Mins',
				forceSelection : true,
				allowBlank : false,
				name : 'timeRoundingPunchMins'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Travel Hours Min',
				maxLength : 9,
				decimalPrecision : 2,
				name : 'travelHoursMin'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Consec Days from Pev Week',
				name : 'isPrevWeekConsecDays'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Sunday is Day 7',
				name : 'isSundayIsDay7'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Calc Fringes',
				checked : true,
				name : 'isCalcFringes'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Does Not Require Hire Loc',
				name : 'isDoesNotRequireHireLocations'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'AM Contract Type',
				maxLength : 20,
				name : 'amContractType'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Sick Time Accrual',
				checked : true,
				name : 'isSickTimeAccrual'
			}]
		}, {
			columnWidth : 0.5,
			xtype : 'container',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			margin : '0 0 0 10',
			defaults : {
				labelWidth : 230,
				xtype : 'checkbox',
				maxWidth : 400,
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Is Apply Producers Week',
				name : 'isApplyProducersWeek'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Gold Time Supported',
				name : 'goldTimeSupported'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Half Day Allowed',
				inputValue : 1,
				unCheckedValue : 0,
				checked : true,
				name : 'isHalfDayAllowed'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				bind : {
					store : '{otRoundingMinsComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				queryMode : 'local',
				valueField : 'value',
				displayField : 'description',
				fieldLabel : 'OT Rounding Mins',
				forceSelection : true,
				allowBlank : false,
				name : 'otRoundingMins'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Travel Hours Max',
				maxLength : 9,
				decimalPrecision : 2,
				name : 'travelHoursMax'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Same OT Bump rate on premium days',
				name : 'isSameBumpOnPremiumDays'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'NDB Allowed',
				name : 'isNdbAllowed'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Force Prem OT Based on 10',
				name : 'isForcePremOtBased10'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Hide Drive Time on Timecard',
				name : 'isHideDriveTime'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Is Non Union',
				name : 'isNonUnion'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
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
	}

	]
});