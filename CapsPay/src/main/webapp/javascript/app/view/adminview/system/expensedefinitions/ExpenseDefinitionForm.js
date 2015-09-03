/**
 * This is ExpDefinition form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'system-expensedefinitionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		//msgTarget : 'side',
		labelWidth : 150,
		labelSeparator : '',
		anchor : '100%'
	},
	items : [ {
		fieldLabel : 'IdexpenseDefinition',
		//anchor : '40%',
		maxWidth : 240,
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'Expense Code',
		maxWidth : 240,
		maxLength : 15,
		allowBlank : false,
		name : 'expenseCode'
	}, {
		fieldLabel : 'Expense Name',
		maxWidth : 450,
		maxLength : 45,
		name : 'expenseName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Expense Description',
		maxWidth : 450,
		name : 'expenseDescription'
	}, {
		fieldLabel : 'Am Pay Code',
		maxWidth : 240,
		maxLength : 40,
		name : 'amPayCode'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Scale Rate',
		maxWidth : 240,
		decimalPrecision : 3,
		maxLength : 9,
		name : 'scaleRate'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Taxable',
			labelWidth : 150,
			width : 190,
			name : 'taxable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Can Pay Expense on a Seperate Check',
			// width:'25%',
			margin : '0 0 0 20',
			labelWidth : 240,
			// maxLength:8,
			name : 'paySepCheck'
		} ]
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Fringeable',
		name : 'fringeable'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract',
			valueField : 'id',
			displayField : 'contractName',
			// reference : 'gridComboItemId',
			width : 300,
			labelWidth : 150,
			queryMode :'local',
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{contractList}'
			}
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Contract Scale Rate',
			decimalPrecision : 4,
			width : '30%',
			margin : '0 0 0 20',
			labelWidth : 130,
			maxLength : 9,
			name : 'contractScaleRate'
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	} 
	]
});