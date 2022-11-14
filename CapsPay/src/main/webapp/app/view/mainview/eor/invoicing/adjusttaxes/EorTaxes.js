/**
 * Main -> EOR - Invoice detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxes', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-invoice-adjusttaxes-eortaxes',
	title : 'EOR Taxes',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesController', 'CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesModel', 'CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesForm', 'CapsPay.view.common.CustomGrid',
			'Ext.grid.plugin.CellEditing'],
	controller : 'main-eor-invoice-adjusttaxes-eortaxes-viewctrl',
	viewModel : {
		type : 'main-eor-invoice-adjusttaxes-eortaxes-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'eorTaxesListGrid',
	formReference : 'eorTaxesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'grid',
		selType : 'cellmodel',
		plugins : [{
			ptype : 'cellediting',
			clicksToEdit : 1,
			pluginId : 'cellediting',
			listeners : {
				beforeedit : 'onGridEditorBeforeEdit'
			}
		}],
		reference : 'eorTaxesListGrid',
		titleText : 'Taxes',
		dockedItems : [{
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
					reference : 'eorTaxesInvoiceGroup',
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
						store : '{eorTaxEmployeeComboList}'
					},
					reference : 'cmbEmployee',
					listeners : {
						select : 'onEmployeeSelect'
					},
					name : 'eorEmployeeId'
				}]
			}]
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
			text : 'State',
			minWidth : 70,
			dataIndex : 'state'
		}, {
			text : 'Description',
			minWidth : 120,
			flex : 1,
			dataIndex : 'description'
		},{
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
		},{
			text : 'Calculated On',
			minWidth : 100,
			align : 'right',
			reference : 'calculatedOnUneditable',
			renderer : Ext.util.Format.usMoney,
			dataIndex : 'amountCalculatedOn'
		}, {
			text : 'Calculated On',
			minWidth : 100,
			align : 'right',
			reference : 'calculatedOnEditable',
			renderer : Ext.util.Format.usMoney,
			dataIndex : 'amountCalculatedOn',
			editor : {
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				allowBlank : false,
				name : 'amountCalculatedOn ',
				minValue : 0,
			}
		}, {
			text : 'Pay Date',
			minWidth : 100,
			align : 'center',
			dataIndex : 'payDate'
		}],
		bind : {
			store : '{eorTaxList}'
		},
		flex : 1
	}, {
		xtype : 'main-eor-adjusttaxes-eortaxesform',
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
				fieldLabel : 'Recoup',
				reference : 'eorTaxesRecoupTotal',
				value : 'US$0.00'
			}, {
				xtype : 'displayfield',
				labelWidth : 80,
				fieldLabel : 'Net Total',
				reference : 'eorTaxesNetTotal',
				value : 'US$0.00'
			}]
		}],
		region : 'south',
		url : '',
		flex : 2,
		maxHeight : 220,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'eorTaxesForm'
	}]
});