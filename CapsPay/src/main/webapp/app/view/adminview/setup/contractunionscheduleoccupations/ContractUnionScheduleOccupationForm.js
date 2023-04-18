/**
 * Admin's setup - Contract Union Schedule Occupation form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-contractunionscheduleoccupationform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'ScheduleOccupationId',
		hidden : true,
		name : 'contractUnionScheduleOccupationId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */

	{
		xtype : 'container',
		margin : '0 0 5 0',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			labelWidth : 150,
			width : '50%'
		},
		items : [{
			xtype : 'container',
			maxWidth : 300,
			layout : {
				type : 'hbox',
				pack : 'start',
				align : 'stretch'
			},
			items : [{
				xtype : 'customtextfield',
				flex : 1,
				fieldLabel : 'Occ Code',
				reference : 'txtOccupationCode',
				maxLength : 20,
				name : 'occupationCode'
			}, {
				xtype : 'button',
				width : 25,
				iconCls : 'magnifier-icon',
				listeners : {
					click : 'openOccupationCodeSearchWin'
				}
			}]

		},

		{
			xtype : 'customtextfield',
			fieldLabel : 'Union Occupation Code',
			maxLength : 20,
			maxWidth : 250,
			margin : '0 0 0 20',
			name : 'unionOccupationCode'
		}]
	}, {
		xtype : 'customtextarea',
		anchor : '100%',
		fieldLabel : 'Description',
		labelWidth : 150,
		maxWidth : 570,
		maxLength : 255,
		reference : 'txtDescription',
		name : 'description'
	}, {
		xtype : 'container',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			labelWidth : 150,
			width : '50%'
		},
		items : [{
			// columnWidth:0.5,
			maxWidth : 300,
			xtype : 'container',
			defaults : {
				labelWidth : 150,
				width : '100%'
			},
			items : [{
				xtype : 'numberfield',
				fieldLabel : 'Guarantee Days',
				value : 0,
				minValue : 0,
				maxLength : 4,
				allowDecimals : false,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				maxWidth : 220,
				reference : 'guaranteeDaysField',
				name : 'guaranteeDays'
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Distant Guarantee Days',
				value : 0,
				minValue : 0,
				maxLength : 4,
				allowDecimals : false,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				maxWidth : 220,
				reference : 'distantGuaranteeDaysField',
				name : 'distantGuaranteeDays'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'W/Comp Type',
				maxWidth : 300,
				valueField : 'workersCompensationType',
				displayField : 'workersCompensationType',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				bind : {
					store : '{wcTypeComboList}'
				},
				reference : 'workersCompensationTypeCombo',
				name : 'workersCompensationTypeCode'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Am Performance Type',
				maxWidth : 300,
				maxLength : 20,
				name : 'amOccCode'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Is Active',
				maxWidth : 400,
				inputValue : 1,
				uncheckedValue : 0,
				checked : true,
				name : 'isActive'
			}, {
				xtype : 'textfield',
				fieldLabel : 'EEO1 Code',
				maxWidth : 300,
				vtype : 'onlyAlphaNumericChar',
				maxLength : 20,
				name : 'eeo1Code'
			}]
		}, {
			columnWidth : 0.5,
			xtype : 'container',
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 150,
				width : '100%'
			},
			items : [{
				xtype : 'customnumberfield',
				fieldLabel : 'Guarantee Hours',
				decimalPrecision : 2,
				minValue : 0,
				maxLength : 9,
				name : 'guaranteeHours',
				reference : 'guaranteeHoursField',
				maxWidth : 250
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Distant Guarantee Hours',
				decimalPrecision : 2,
				minValue : 0,
				maxLength : 9,
				name : 'distantGuaranteeHours',
				reference : 'distantGuaranteeHoursField',
				maxWidth : 250
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allowed For Corp',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isAllowedForCorp',
				maxWidth : 300
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Calc Prod Fee',
				inputValue : 1,
				uncheckedValue : 0,
				disabled : true,
				name : 'isCalcProdFee',
				reference : 'calcProdFeeField',
				maxWidth : 300,
				listeners : {
					change : 'onCalcProdFeeChange'
				}
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Is Talent (CA)',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isTalent',
				maxWidth : 300
			}, {
				xtype : 'checkbox',
				fieldLabel : 'NY MTF',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isNyMtf',
				maxWidth : 300
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Presumed Salary',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isPresumedSalary',
				maxWidth : 300,
				listeners : {
					change : 'onIsPresumedSalaryChange'
				}
			}, {
				xtype : 'customnumberfield',				
				padding : '-30 0 0 175',				
				decimalPrecision : 2,
				disabled : true,
				minValue : 0,
				maxLength : 9,	
				name : 'presumedSalary',						
				reference : 'presumedSalary',
				maxWidth : 75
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
		}]
	}]
});