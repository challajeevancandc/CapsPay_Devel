Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBilling', {
	extend : 'Ext.form.Panel',
	xtype : 'main-eor-invoice-adjustBilling',
	title : 'Billing Adjustment',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.eor.invoicing.AdjustBillingController',
			'CapsPay.view.mainview.eor.invoicing.AdjustBillingModel',
			'CapsPay.view.mainview.eor.invoicing.AdjustBillingForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'main-eor-invoice-adjustBilling-viewctrl',
	viewModel : {
		type : 'main-eor-invoice-adjustbilling-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'adjustBillingListGrid',
	formReference : 'adjustBillingForm',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		reference : 'adjustBillingListGrid',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			layout : 'column',
			defaults:{
				labelAlign : 'top',
				labelSeparator : ''
			},
			
			
			items : [ {
				columnWidth : 0.25,
				maxWidth : 320,
				xtype : 'fieldcontainer',
				layout : 'vbox',
				defaults : {
					xtype : 'combo'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Invoice Group',
//					labelWidth : 120,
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
					forceSelection : true,
					reference : 'employeeNameCombo',
					name : 'eorEmployeeId',
					maxWidth : 600,
					listeners : {
						select : 'onEmployeeSelect'
					}
				} ]
			}/*, {
				xtype : 'combo',
				selectOnFocus : true,
				padding : '27 0 0 30px',
				fieldLabel : 'Billing Type',
				valueField : 'BillingTypeId',
				displayField : 'Description',
				queryMode : 'local',
				cls : 'tbLblCls',
				name : 'BillingTypeId',
				reference : 'billingTypeCombo',
				labelWidth : 50,
				anchor : '25%'
			}*/]
		} ],
		columns : [{
			text : 'Last Name',
			minWidth : 100,
			hidden : false,
			dataIndex : 'lastName'
		}, {
			text : 'First Name',
			minWidth : 100,
			hidden : false,
			dataIndex : 'firstName'
		}, {
			text : 'SSN',
			minWidth : 100,
			hidden : false,
			dataIndex : 'ssn'
		}, {
			text : 'Job Title',
			minWidth : 200,
			hidden : false,
			dataIndex : 'scheduleOccupation'
		}, {
			text : 'Billing Type',
			minWidth : 200,
			hidden : false,
			dataIndex : 'taxTypeDescription'
		}, {
			text : 'Tax Rate',
			minWidth : 90,
			hidden : false,
			dataIndex : 'taxRate',
			renderer:  Ext.util.Format.numberRenderer('0.000000')
		}, {
			text : 'Calc By',
			minWidth : 90,
			hidden : false,
			dataIndex : 'calculateBy'
		}, {
			text : 'Billed On',
			minWidth : 90,
			hidden : false,
			dataIndex : 'amountBilledOn',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Amount',
			minWidth : 90,
			hidden : false,
			dataIndex : 'taxableAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}],
		bind : {
			store : '{billingList}'
		},
		flex : 1
	}, {
		xtype : 'main-eor-invoice-adjustbillingform',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			enableOverflow : true,
			reference : 'adjustBilling',
			items : [ {
				xtype : 'button',
				text : 'Save',
				handler : 'onSaveBtnClick'
			},
			 {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : 'refresh-icon',
				handler : 'onRefreshBtnClick'
			}
			]
		} ],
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
	}
	]
});