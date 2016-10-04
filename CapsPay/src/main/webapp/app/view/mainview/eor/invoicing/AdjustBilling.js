Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBilling', {
	extend : 'Ext.form.Panel',
	xtype : 'main-eor-invoice-adjustBilling',
	title : 'Billing Adjustment',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.invoicing.AdjustBillingController', 'CapsPay.view.mainview.eor.invoicing.AdjustBillingModel', 'CapsPay.view.mainview.eor.invoicing.AdjustBillingForm', 'CapsPay.view.common.CustomGrid'],
	controller : 'main-eor-invoice-adjustBilling-viewctrl',
	viewModel : {
		type : 'main-eor-invoice-adjustbilling-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'adjustBillingListGrid',
	formReference : 'adjustBillingMainForm',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		reference : 'adjustBillingListGrid',
		modelName : 'CapsPay.model.eor.AdjustBilling',
		enableGridFilter : true,
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'top',
			layout : 'column',
			defaults : {
				labelAlign : 'top',
				labelSeparator : ''
			},

			items : [{
				// columnWidth : 0.25,
				xtype : 'fieldcontainer',
				layout : 'vbox',
				defaults : {
					xtype : 'combo'
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Invoice Group',
					// labelWidth : 120,
					reference : 'eorBillingInvoiceGroup',
					name : 'invoiceGroupId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					labelAlign : 'top',
					bind : {
						store : '{employeeList}'
					},
					valueField : 'eorEmployeeId',
					displayField : 'employeeDescription',
					queryMode : 'local',
					fieldLabel : 'Employee (search using Last name)',
					cls : 'tbLblCls',
					// minWidth : 350,
//					forceSelection : true,
					reference : 'employeeNameCombo',
					name : 'eorEmployeeId',
					minWidth : 350,
					listeners : {
						select : 'onEmployeeSelect'
					}
				}]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				margin : '30 0 0 30',
				fieldLabel : 'Billing Type',
				valueField : 'billingTypeId',
				displayField : 'billingTypeDescription',
				queryMode : 'local',
				cls : 'tbLblCls',
				name : 'billingTypeId',
				reference : 'billingTypeCombo',
				bind : {
					store : '{billingTypeComboList}'
				},
				labelWidth : 50,
				minWidth : 250,
				listeners : {
					change : 'onBillingTypeSelect'
				}
			}]
		}],
		columns : [{
			xtype : 'rownumberer'
		}, {
			text : 'Last Name',
			minWidth : 200,
			hidden : false,
			dataIndex : 'lastName',
			filterField : true
		}, {
			text : 'First Name',
			minWidth : 200,
			hidden : false,
			dataIndex : 'firstName',
			filterField : true
		}, {
			text : 'SSN',
			minWidth : 150,
			hidden : false,
			dataIndex : 'ssn',
			filterField : true
		}, {
			text : 'Job Title',
			minWidth : 250,
			hidden : false,
			dataIndex : 'scheduleOccupation',
			filterField : true
		}, {
			text : 'Billing Type',
			minWidth : 350,
			hidden : false,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Tax Rate',
			minWidth : 90,
			hidden : false,
			dataIndex : 'taxRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			filterField : true
		}, {
			text : 'Calc By',
			minWidth : 90,
			hidden : false,
			dataIndex : 'calculateBy',
			filterField : true
		}, {
			text : 'Billed On',
			minWidth : 90,
			hidden : false,
			dataIndex : 'amountBilledOn',
			renderer : function(value) {
				return '$' + Ext.util.Format.number(value, '0.00');
			},
			filterField : true
		}, {
			text : 'Amount',
			minWidth : 90,
			hidden : false,
			dataIndex : 'amount',
			renderer : function(value) {
				return '$' + Ext.util.Format.number(value, '0.00');
			},
			filterField : true
		}],
		bind : {
			store : '{billingList}'
		},
		flex : 1
	}, {
		xtype : 'main-eor-invoice-adjustbillingform',
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'top',
			// enableOverflow : true,
			reference : 'adjustBilling',
			items : [{
				xtype : 'button',
				text : 'Clear',
				handler : 'onClearBtnClick'
			}, {
				xtype : 'button',
				text : 'Save',
				handler : 'onSaveValidateForm'
			}, {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : 'refresh-icon',
				handler : 'onRefreshBtnClick'
			}]
		}],
		region : 'south',
		url : 'adjustBillingController/saveOrUpdateBilling',
		flex : 2,
		maxHeight : 600,
		split : true,
		collapsible : true,
		isDeleteBtn : false,
		hideCollapseTool : true,
		header : false,
		reference : 'adjustBillingForm'
	}]
});