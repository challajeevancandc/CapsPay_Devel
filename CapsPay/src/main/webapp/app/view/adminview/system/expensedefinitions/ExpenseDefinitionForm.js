/**
 * This is ExpDefinition form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionForm',
				{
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
						// msgTarget : 'side',
						labelWidth : 150,
						labelSeparator : '',
						anchor : '100%'
					},
					items : [
					/* hidden field value is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'ExpenseDefinitionId',
						name : 'expenseDefinitionId',
						reference : 'expenseDefinitionField',
						hidden : true
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					},
					/* end */
					{
						fieldLabel : 'Expense Code',
						maxWidth : 240,
						maxLength : 5,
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
						maxLength : 5,
						name : 'amPayCode'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Scale Rate',
						maxWidth : 240,
						decimalPrecision : 6,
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
							inputValue : 1,
							uncheckedValue : 0,
							width : 190,
							reference : 'cbIsTaxable',
							name : 'isTaxable',
							listeners : {
								change : 'onIsTaxableChecked'
							}
						}, {
							xtype : 'checkbox',
							fieldLabel : 'Can Pay Expense on a Seperate Check',
							// width:'25%',
							margin : '0 0 0 20',
							labelWidth : 240,
							inputValue : 1,
							uncheckedValue : 0,
							name : 'isAllowPaySepCheck',
							reference : 'cbCanPayExpenseOnSeperateCheck'
						} ]
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Fringeable',
						inputValue : 1,
						uncheckedValue : 0,
						name : 'isFringeable'
					}, {
						xtype : 'fieldcontainer',
						anchor : '80%',
						layout : 'hbox',
						items : [ {
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Contract',
							valueField : 'contractId',
							displayField : 'contractName',
							reference : 'contractNameCombo',
							width : 300,
							labelWidth : 150,
							queryMode : 'local',
							listConfig : {
								minWidth : 350
							},
							bind : {
								store : '{contractComboList}'
							},
							submitValue : false,
							name : 'contractId',
							listeners : {
								select : 'onContractNameSelect'
							}
						},
						{
							xtype : 'customnumberfield',
							fieldLabel : 'Contract Scale Rate',
							decimalPrecision : 6,
							width : '30%',
							margin : '0 0 0 20',
							labelWidth : 130,
							maxLength : 9,
							reference : 'contractScaleRateField',
							submitValue : false,
							name : 'contractScaleRate'
						} ]
					}, {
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
					} ]
				});