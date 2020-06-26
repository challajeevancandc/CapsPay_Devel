/**
 * Main -> EOR - Invoice detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductions', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-invoice-adjustdeductions',
	title : 'Adjust Deductions',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductionsController', 'CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductionsModel', 'CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductionsForm', 'CapsPay.view.common.CustomGrid',
			'Ext.grid.plugin.CellEditing'],
	controller : 'main-eor-invoice-adjustdeductions-viewctrl',
	viewModel : {
		type : 'main-eor-invoice-adjustdeductions-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'adjustDeductionsListGrid',
	formReference : 'adjustDeductionsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'north',
		xtype : 'form',
		border : false,
		bodyPadding : 5,
		dock : 'top',
		layout : 'column',
		reference : 'eorTaxesSearch',
		bodyStyle : 'background:none !important;',
		defaults : {
			margin : '0 0 0 5',
			xtype : 'container',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			}
		},
		items : [{
			columnWidth : .20,
			maxWidth : 240,
			defaults : {
				labelWidth : 55,
				labelSeparator : ''
			},
			items : [{
				xtype : 'displayfield',
				labelWidth : 90,
				fieldLabel : 'Invoice Group :',
				reference : 'postTaxDeductionsInvoiceGroup',
				value : '229834'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Employee (Search using Last Name)',
				labelAlign : 'top',
				valueField : 'eorEmployeeId',
				displayField : 'employeeDescription',
				forceSelection : true,
				listConfig : {
					minWidth : 200
				},
				queryMode : 'local',
				bind : {
					store : '{postTaxDeductionEmployeeComboList}'
				},
				reference : 'cmbEmployee',
				listeners : {
					select : 'onEmployeeSelect'
				},
				name : 'eorEmployeeId'
			}]
		}]
	}, {
		xtype : 'form',
		region : 'center',
		scrollable : true,
		border : false,
		layout : {
			type : 'vbox',
			pack : 'start',
			align : 'stretch'
		},
		items : [{
			xtype : 'grid',
			reference : 'eorTaxesListGrid',
			height : 250,
			title : 'EOR Tax List',
			columns : [{
				xtype : 'rownumberer',
				resizable : true
			}, {
				text : 'Last Name',
				minWidth : 120,
				dataIndex : 'lastName',
				renderer : function(value) {
					return value.toUpperCase();
				}
			}, {
				text : 'First Name',
				minWidth : 120,
				dataIndex : 'firstName',
				renderer : function(value) {
					return value.toUpperCase();
				}
			}, {
				text : 'Middle Initial',
				minWidth : 60,
				hidden : true,
				dataIndex : 'middleInitial'
			}, {
				text : 'SSN',
				minWidth : 120,
				renderer : 'ssnRenderer',
				dataIndex : 'ssn'
			}, {
				text : 'State',
				minWidth : 70,
				dataIndex : 'state'
			}, {
				text : 'Description',
				minWidth : 120,
				flex : 1,
				dataIndex : 'description'
			}, {
				text : 'Amount',
				minWidth : 90,
				dataIndex : 'amount',
				align : 'right',
				renderer : Ext.util.Format.usMoney
			}, {
				text : 'Calculated On',
				minWidth : 100,
				align : 'right',
				renderer : Ext.util.Format.usMoney,
				dataIndex : 'amountCalculatedOn'
			}, {
				text : 'Pay Date',
				minWidth : 100,
				align : 'center',
				dataIndex : 'payDate'
			}],
			bind : {
				store : '{eorTaxList}'
			}
		}, {
			xtype : 'grid',
			reference : 'postTaxDeductionsListGrid',
			height : 200,
			margin : '10 0 0 0',
			title : 'Post Tax Deductions',
			selType : 'cellmodel',
			plugins : [{
				ptype : 'cellediting',
				clicksToEdit : 1,
				pluginId : 'cellediting',
				listeners : {
					beforeedit : 'onGridEditorBeforeEdit'
				}
			}],
			columns : [{
				xtype : 'rownumberer',
				resizable : true
			}, {
				text : 'Last Name',
				minWidth : 120,
				dataIndex : 'lastName',
				renderer : function(value) {
					return value.toUpperCase();
				}
			}, {
				text : 'First Name',
				minWidth : 120,
				dataIndex : 'firstName',
				renderer : function(value) {
					return value.toUpperCase();
				}
			}, {
				text : 'Middle Initial',
				minWidth : 60,
				hidden : true,
				dataIndex : 'middleInitial'
			}, {
				text : 'SSN',
				minWidth : 120,
				renderer : 'ssnRenderer',
				dataIndex : 'ssn'
			}, {
				text : 'Description',
				minWidth : 120,
				flex : 1,
				dataIndex : 'description'
			}, {
				text : 'Amount',
				minWidth : 90,
				dataIndex : 'amount',
				align : 'right',
				renderer : Ext.util.Format.usMoney,
				editor : {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					allowBlank : false,
					name : 'amount',
					minValue : 0,
					listeners : {
						change : 'changeNetTotal',
						blur : 'setNetAmountAfterBlur'
					}
				}
			}, {
				text : 'Calculated On',
				minWidth : 100,
				align : 'right',
				renderer : Ext.util.Format.usMoney,
				dataIndex : 'amountCalculatedOn'
			}, {
				text : 'Pay Date',
				minWidth : 100,
				align : 'center',
				dataIndex : 'payDate'
			}],
			bind : {
				store : '{postTaxDeductionsList}'
			}
		}]
	}, {
		xtype : 'main-eor-adjustdeductionsform',
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'top',
			items : [{
				xtype : 'button',
				text : 'Save',
				handler : 'onSaveValidateForm'
			}, {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : 'refresh-icon',
				handler : 'onRefreshBtnClick'
			}, '->', {
				xtype : 'displayfield',
				labelWidth : 80,
				fieldLabel : 'Total Amount',
				reference : 'totalDeductionsAmount',
				width : '12%',
				value : 'US$0.00'
			}, {
				xtype : 'displayfield',
				labelWidth : 60,
				fieldLabel : 'Net Total',
				reference : 'postTaxDeductionsNetTotal',
				width : '12%',
				value : 'US$0.00'
			}]
		}],
		region : 'south',
		url : '',
		flex : 1,
		maxHeight : 150,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'adjustDeductionsForm'
	}]
});