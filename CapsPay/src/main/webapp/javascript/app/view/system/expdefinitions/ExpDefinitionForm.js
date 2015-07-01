/**
 * This is ExpDefinition form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'expdefinitionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%'
	// labelStyle: 'font-weight:bold'
	},
	items : [ {
		fieldLabel : 'IdexpenseDefinition',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'IdexpenseDefinition'
	}, {
		fieldLabel : 'Expense Code',
		anchor : '25%',
		maxLength : 15,
		name : 'ExpenseCode'
	}, {
		fieldLabel : 'Expense Name',
		anchor : '50%',
		maxLength : 45,
		name : 'ExpenseName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Expense Description',
		anchor : '60%',
		name : 'ExpenseDescription'
	}, {
		fieldLabel : 'Am Pay Code',
		anchor : '25%',
		maxLength : 40,
		name : 'AmPayCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Scale Rate',
		anchor : '30%',
		hideTrigger : true,
		maxLength : 9,
		name : 'ScaleRate'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Taxable',
			labelWidth : 150,
			// width:'40%',
			name : 'Taxable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Can Pay Expense on a Seperate Check',
			// width:'25%',
			padding : '0 0 0 40px',
			labelWidth : 240,
			// maxLength:8,
			name : 'PaySepCheck'
		} ]
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Fringeable',
		// anchor:'40%',
		name : 'Fringeable'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			fieldLabel : 'Contract',
			valueField : 'id',
			displayField : 'contractName',
			// reference : 'gridComboItemId',
			width : '50%',
			labelWidth : 150,
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{contractList}'
			}
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Contract Scale Rate',
			width : '30%',
			padding : '0 0 0 20px',
			labelWidth : 130,
			hideTrigger : true,
			maxLength : 9,
			name : 'ContractScaleRate'
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
//		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		},
		{
			xtype : 'tbspacer',
			width : 5
		}, 
		{
			xtype : 'displayfield',
			name : 'updateUser'
		},
		{
			xtype : 'tbspacer',
			width : 50
		}, 
		{
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	}
	]
});