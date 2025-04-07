/**
 * Expense window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.expense.Expense', {
	extend : 'Ext.window.Window',
	requires : ['Ext.window.Window', 'Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.timecard.expense.ExpenseController', 'CapsPay.view.timecard.expense.ExpenseModel', 'CapsPay.view.common.CustomForm'],

	viewModel : {
		type : 'timecard-expense-viewmodel'
	},
	controller : 'timecard-expense-viewctrl',

	gridReference : 'timecardExpenseGrid',
	formReference : 'timecardExpenseForm',
	layout : 'border',
	modal : true,
	autoShow : false,
	closable : true,
	width : 950,
	height : 550,
	title : 'TimeCard Expenses',
	items : [{
		region : 'center',
		xtype : 'grid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.timecard.Expense',
		reference : 'timecardExpenseGrid',
		flex : 1,
		autoScroll : true,
		// title : 'TimeCard Deductions',
		columns : [{
			xtype : 'rownumberer',
			resizable : true,
			width : 40
		}, {
			text : 'Timecard Expense Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'timecardExpenseId'
		}, {
			text : 'Timecard Expense Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'timecardExpenseId'
		},{
			text : 'Is Home State',
			hidden : true,
			minWidth : 100,
			dataIndex : 'isHomeState'
		}, {
			text : 'Expense Name',
			minWidth : 300,
			dataIndex : 'expenseName'
		}, {
			text : 'Expense Definition Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'expenseDefinitionId'
		}, {
			text : 'Amount',
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'expenseTaxable'
		}, {
			text : 'Quantity',
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'expenseQuantity'
		}, {
			text : 'Rate',
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			dataIndex : 'expenseRate'
		}, {
			text : 'Client Prod Job Number',
			minWidth : 200,
			dataIndex : 'productionJobNumberDescription'
		}, {
			text : 'Client Prod Job Number Id',
			minWidth : 200,
			hidden : true,
			dataIndex : 'clientProdJobNumberId'
		}, {
			text : 'Date',
			minWidth : 100,
			dataIndex : 'expenseDate'
		}, {
			text : 'Location Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'locationId'
		}, {
			text : 'TK1 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk1Column',
			dataIndex : 'tk1Value'
		}, {
			text : 'TK2 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk2Column',
			dataIndex : 'tk2Value'
		}, {
			text : 'TK3 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk3Column',
			dataIndex : 'tk3Value'
		}, {
			text : 'TK4 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk4Column',
			dataIndex : 'tk4Value'
		}, {
			text : 'TK5 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk5Column',
			dataIndex : 'tk5Value'
		}, {
			text : 'TK6 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk6Column',
			dataIndex : 'tk6Value'
		}, {
			text : 'TK7 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk7Column',
			dataIndex : 'tk7Value'
		}, {
			text : 'TK8 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk8Column',
			dataIndex : 'tk8Value'
		}, {
			text : 'TK9 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk9Column',
			dataIndex : 'tk9Value'
		}, {
			text : 'TK10 Val',
			minWidth : 100,
			hidden : true,
			reference : 'tk10Column',
			dataIndex : 'tk10Value'
		}, {
			text : 'UpdateCount',
			hidden : true,
			minWidth : 100,
			dataIndex : 'updateCount'
		}, {
			text : 'Expense Location',
			hidden : true,
			minWidth : 100,
			dataIndex : 'expenseLocation'
		}, {
			text : 'ProjectLocationId',
			hidden : true,
			minWidth : 100,
			dataIndex : 'projectLocationId'
		},{
			text : 'isActive',
			hidden : true,
			minWidth : 100,
			dataIndex : 'isActive'
		}],
		bind : {
			store : '{timecardExpenseList}'
		},
		listeners : {
			itemclick : 'onExpenseRecordSelect'
		},
		flex : 1
	}, {
		xtype : 'form',
		region : 'south',
		url : 'expenseController/saveOrUpdateExpense',
		flex : 2,
		maxHeight : 500,
		scrollable : true,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'timecardExpenseForm',
		layout : 'anchor',
		bodyPadding : 5,
		tbar : [{
			xtype : 'button',
			text : 'Clear',
			reference : 'clearButton',
			handler : 'onClearBtnClick'
		}, {
			xtype : 'button',
			text : 'Save',
			reference : 'saveButton',
			handler : 'onSaveValidateForm'
		}, {
			xtype : 'button',
			text : 'Delete',
			reference : 'deleteButton',
			handler : 'onDeleteBtnClick'
		}, {
			xtype : 'button',
			text : 'Refresh List',
			handler : 'onRefreshListBtnClick'
		}, {
			xtype : 'button',
			text : 'Close',
			handler : 'onCloseBtnClick'
		},{
			xtype : 'button',
			text : 'Save CC',
			hidden : true,
			disabled: true,
			reference : 'saveCCButton',
			handler : 'onSaveCCClick'
		}],
		items : [{
			xtype : 'panel',
			margin : '10 0 10 0',
			style : 'text-align : center;',
			html : "<b>You can enter Quantity and Rate, Quantity and Amount, or all three</b>"
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				margin : '0 0 0 0'
			},
			items : [
			// hidden field used for save/update operation
			{
				xtype : 'hiddenfield',
				name : 'timecardExpenseId'
			}, {
				xtype : 'hiddenfield',
				name : 'updateCount'
			}, {
				xtype : 'hiddenfield',
				name : 'projectEmployeeExpenseId'
			},
			// end
			{
				xtype : 'combo',
				selectOnFocus : true,
				allowBlank : false,
				labelWidth : 70,
				valueField : 'expenseDefinitionId',
				displayField : 'expenseName',
				queryMode : 'local',
				fieldLabel : 'Expense',
				width : 330,
				// maxWidth : 250,
				reference : 'expenseCombo',
				name : 'expenseDefinitionId',
				bind : {
					store : '{expenseComboList}'
				},
				listeners : {
					select : 'onExpenseSelect'
				}
			},{
				xtype : 'displayfield',
				hidden : true,
				labelWidth : 70,
				fieldLabel : 'Expense',
				width : 330,
				reference : 'expenseReadOnlyCombo'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Quantity',
				allowBlank : false,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 130,
				labelWidth : 60,
				decimalPrecision : 2,
				maxLength : 13,
				maxValue : 9999999,
				reference : 'expenseQuantityField',
				name : 'expenseQuantity',
				listeners : {
					blur : 'onCalculateAmount'
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				margin : '0 0 0 10',
				decimalPrecision : 4,
				width : '25%',
				maxWidth : 130,
				labelWidth : 50,
				maxValue : 999999999,
				maxLength : 14,
				name : 'expenseRate',
				reference : 'expenseRateField',
				value : '0.00',
				listeners : {
					blur : 'onCalculateAmount'
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Amount',
				margin : '0 0 0 10',
				decimalPrecision : 2,
				width : '25%',
				maxWidth : 150,
				maxValue : 999999999,
				labelWidth : 50,
				value : '0.00',
				maxLength : 14,
				reference : 'expenseTaxableField',
				readOnly : true,
				name : 'expenseTaxable'
			}]
		},{
			xtype : 'container',
			width : 950,
			reference : 'workDatesFieldSet',
				layout : 'hbox',
				defaults : {
					labelSeparator : '',
					labelWidth: 50,
					width: 50,
				},
				items : [{
					xtype : 'checkbox',
				//	labelAlign : 'left',
					margin : '3 0 5 0',
					fieldLabel : 'Date1',
					reference : 'date0Name',
					name : 'date1Value',
					checked : false,
					hidden: true,
					listeners: {
						change: 'onDate0CheckBoxChange'
					}
				}, {
					xtype : 'checkbox',
				//	align : 'left',
					margin : '3 0 5 40',
					fieldLabel : 'Date2',
					reference : 'date1Name',
					name : 'date2Value',
					checked: false,
					hidden: true,
					listeners: {
						change: 'onDate1CheckBoxChange'
					}
				}, {
					xtype : 'checkbox',
					margin : '3 0 5 38',
					fieldLabel : 'Date3',
					reference : 'date2Name',
					name : 'date3Value',
					checked: false,
					hidden: true,
					listeners: {
						change: 'onDate2CheckBoxChange'
					}
				}, {
					xtype : 'checkbox',
					margin : '3 0 5 40',
					fieldLabel : 'Date4',
					reference : 'date3Name',
					name : 'date4Value',
					checked: false,
					hidden: true,
					listeners: {
						change: 'onDate3CheckBoxChange'
					}
				}, {
					xtype : 'checkbox',
					margin : '3 0 5 42',
					fieldLabel : 'Date5',
					reference : 'date4Name',
					name : 'date5Value',
					checked: false,
					hidden: true,
					listeners: {
						change: 'onDate4CheckBoxChange'
					}
				},{
					xtype : 'checkbox',
					margin : '3 0 5 43',
					fieldLabel : 'Date6',
					reference : 'date5Name',
					name : 'date6Value',
					checked: false,
					hidden: true,
					listeners: {
						change: 'onDate5CheckBoxChange'
					}
				}, {
					xtype : 'checkbox',
					margin : '3 0 5 45',
					fieldLabel : 'Date7',
					reference : 'date6Name',
					name : 'date7Value',
					checked: false,
					hidden: true,
					listeners: {
						change: 'onDate6CheckBoxChange'
					}
				},{
					xtype : 'datefield',
					fieldLabel : 'Other Date',
					reference : 'otherDateField',
					format : 'Y-m-d',
					width: 175,
					labelWidth: 70,
					margin : '3 0 5 40',
					allowBlank : true,
					name : 'otherDate',
					hidden : true,
					listeners: {
						focus: 'onDateFieldFocus',
                        change: 'onDateFieldChange'
					}
				}]
		}, {
			xtype : 'fieldcontainer',
			// anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				margin : '0 0 0 0'
			},
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Date',
				reference : 'expenseDateField',
				format : 'Y-m-d',
				labelWidth : 70,
				width : 180,
				allowBlank : false,
				name : 'expenseDate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				margin : '0 0 0 10',
				allowBlank : false,
				fieldLabel : 'Location',
				valueField : 'projectLocationId',
				displayField : 'locationCode',
				queryMode : 'local',
				maxWidth : 200,
				labelWidth : 60,
				name : 'projectLocationId',
				reference : 'locationCombo',
				bind : {
					store : '{loactionComboList}'
				}
			}, {
				xtype : 'textfield',
				fieldLabel : 'Expense Location',
				name : 'expenseLocation',
				margin : '0 0 0 10',
				width : 200,
				reference : 'expenseLocationField',
				hidden : false
			}, {
				xtype : 'combo',
				fieldLabel : 'Client Prod Job Num',
				margin : '0 0 0 10',
				labelWidth : 120,
				reference : 'clientProdjobNumberCombo',
				listConfig : {
					minWidth : 270
				},
				bind : {
					store : '{clientProdJobNumberComboList}'
				},
				valueField : 'clientProductionJobNumberId',
				displayField : 'productionJobNumberDescription',
				//tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{clientProductionJobNumberId} - {productionJobNumberDescription}', '</div>', '</tpl>'),
				queryMode : 'local',
				name : 'clientProdJobNumberId'
			}]
		}, {
			xtype : 'fieldset',
			width : 690,
			title : 'Tracking keys',
			reference : 'trackingKeysFieldSet',
			layout : 'vbox',
			items : [{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					labelSeparator : '',
					labelAlign : 'top',
					margin : '0 5 0 0',
					width : 120
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : 'TK1',
					reference : 'tk1Name',
					name : 'tk1Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK2',
					reference : 'tk2Name',
					name : 'tk2Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK3',
					reference : 'tk3Name',
					name : 'tk3Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK4',
					reference : 'tk4Name',
					name : 'tk4Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK5',
					reference : 'tk5Name',
					name : 'tk5Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					labelSeparator : '',
					labelAlign : 'top',
					margin : '0 5 0 0',
					width : 120
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : 'TK6',
					reference : 'tk6Name',
					name : 'tk6Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK7',
					reference : 'tk7Name',
					name : 'tk7Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK8',
					reference : 'tk8Name',
					name : 'tk8Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK9',
					reference : 'tk9Name',
					name : 'tk9Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}, {
					xtype : 'textfield',
					fieldLabel : 'TK10',
					reference : 'tk10Name',
					name : 'tk10Value',
					listeners: {
						specialKey: 'onTrackingKeysBlur'
					}
				}]
			}]
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [{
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
				labelWidth : 15,
				fieldLabel : ' @ '
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				name : 'updateDatetime'
			}]
		}]
	}

	],
	listeners : {
		afterrender : 'onExpenseViewRender'
	}
});