/**
 * Admin's client - Client Employee Sick Time Accrual form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrualForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientemployeesicktimeaccrualform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'ClientEmployeeSickTimeAccrual Id',
		hidden : true,
		name : 'clientEmployeeSickTimeAccrualId',
		reference : 'clientEmployeeSickTimeAccrualId',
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
		xtype : 'container',
		layout : 'column',
		items : [ {
			xtype : 'hiddenfield',
			fieldLabel : 'EorEmployee Id',
			name : 'eorEmployeeId',
			allowBlank : false,
			reference : 'txtEorEmployeeId'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'SSN',
			maxWidth : 224,
			labelWidth : 120,
			allowBlank : false,
			name : 'ssn',
			reference : 'txtSSN',
			maskRe : /[+0-9]/,
			maskType : 'ssn',
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}, {
			xtype : 'button',
			iconCls : 'magnifier-icon',
			cls : 'searchButton',
			tooltip : 'Find Employee',
			margin : '0 0 0 5',
			listeners : {
				click : 'onFindEorEmployeeBtnClick'
			}
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Employee Name',
			fieldCls : 'displayfield-crew',
			maxWidth : 500,
			labelWidth : 120,
			margin : '0 0 0 10',
			reference : 'txtEmployeeName'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Last Name',
			reference : 'txtLastName',
			name : 'lastName'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'First Name',
			reference : 'txtFirstName',
			name : 'firstName'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Employee Type',
			reference : 'txtEmployeeType',
			name : 'employeeType'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Corp Name',
			reference : 'txtCorpName',
			name : 'corporationName'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		margin : '5 0 0 0',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Sick Time Accrual',
			labelWidth : 120,
			maxWidth : 250,
			name : 'sickTimeAccrualRuleId',
			bind : {
				store : '{sickTimeAccrualRulesComboList}'
			},
			listConfig : {
				minWidth : 200
			},
			allowBlank : false,
			valueField : 'sickTimeAccrualRuleId',
			displayField : 'ruleName',
			reference : 'sickTimeAccrualRuleName',
			queryMode : 'local'
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Front Load Hours',
			minValue : 0,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			allowDecimals : false,
			maxWidth : 250,
			labelWidth : 120,
			maxLength : 4,
			margin : '0 0 0 10',
			name : 'frontLoadHours'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		margin : '5 0 0 0',
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Max Accrual Per Year',
			labelWidth : 120,
			maxLength : 4,
			minValue : 0, // prevents negative numbers
			maxWidth : 250,
			allowBlank : false,
			decimalPrecision : 0,
			name : 'maximumAccrualPerYear'
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Available Balance Cap',
			margin : '0 0 0 10',
			minValue : 0,
			decimalPrecision : 0,
			maxWidth : 250,
			labelWidth : 120,
			maxLength : 4,
			name : 'availableBalanceCap'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		margin : '5 0 0 0',
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Apply Sick Time',
			labelWidth : 120,
			minWidth : 250,
			checked : true,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isApplySickTime'
		}, {
			xtype : 'checkbox',
			margin : '0 0 0 10',
			fieldLabel : 'Force Eligibility',
			labelWidth : 120,
			minWidth : 250,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isForceEligibility'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 120,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 10,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	} ]
});