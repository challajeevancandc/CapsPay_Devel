/**
 * Admin's client - Client Sick Time Accrual Rules form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientsicktimeaccrualrulesform',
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
		fieldLabel : 'clientSickTimeAccrualRule Id',
		hidden : true,
		name : 'clientSickTimeAccrualRuleId',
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
		layout : 'vbox',
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Sick Time Accrual',
			labelWidth : 120,
			// anchor : '35%',
			maxWidth : 300,
			name : 'sickTimeAccrualRuleId',
			bind : {
				store : '{sickTimeAccrualRulesComboList}'
			},
			listConfig : {
				minWidth : 150
			},
			allowBlank : false,
			valueField : 'sickTimeAccrualRuleId',
			displayField : 'ruleName',
			reference : 'sickTimeAccrualRuleName',
			queryMode : 'local'
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Max Accrual Per Year',
			labelWidth : 120,
			maxLength : 4,
			minValue : 0, // prevents negative numbers
			maxWidth : 250,
			allowBlank : false,
			decimalPrecision : 0,
			name : 'maximumAccrualPerYear'
		}]
	},
	{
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
			margin : '0 0 0 0',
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