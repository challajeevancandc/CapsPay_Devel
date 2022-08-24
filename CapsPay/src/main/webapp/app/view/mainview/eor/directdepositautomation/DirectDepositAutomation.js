/**
 * Main's EOR - DirectDepositAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomation', {
	extend : 'Ext.container.Container',
	xtype : 'eor-directdepositautomation',
	title : 'Direct Deposit Automation',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomationModel', 'CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomationController', 'Ext.grid.plugin.CellEditing'],
	controller : 'eor-directdepositautomation-viewctrl',
	viewModel : {
		type : 'eor-directdepositautomation-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'directDepositAutomationGrid',
	formReference : 'directDepositAutomationForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		region : 'center',
		reference : 'directDepositAutomationGrid',
		tbar : [{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Bank',
				labelWidth : 50,
				cls : 'tbLblCls',
				maxWidth : 250,
				emptyText : 'Select Bank...',
				reference : 'gridBankCmb',
				valueField : 'bankAccountId',
				displayField : 'bankName',
				queryMode : 'local',
				forceSelection : true,
				labelSeparator : '',
				bind : {
					store : '{bankAccountList}'
				},
				listConfig : {
					minWidth : 350
				},
				listeners : {
					select : 'onBankSelect'
				}
			},  {
				xtype : 'button',
				text : 'Generate DD File',
				margin : '0 0 0 10',
				reference : 'generateDDFilebtn',
				listeners : {
					click : 'onGenerateDDFileBtnClick'
				}
			}]
		}],
		selType : 'checkboxmodel',
		selModel : {
			checkOnly : true,
			mode : "MULTI",
			listeners : {
				selectionchange : 'onGridCheckBoxSelect'
			}
		},
		// for paging
		enablePaging : {
			storeName : '{directDepositAutomationList}',
			refresh : false,
			buttons : [{
				text : 'Refresh',
				handler : 'onRefreshBtnClick',
				iconCls: 'x-fa fa-refresh color-green small-btn-font-size',
				reference : 'refreshBtn'
			}]
		},
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			items : [{
				xtype : 'displayfield',
				reference : 'refTotalAmount',
				labelStyle : 'font-weight : bold',
				labelWidth : 95,
				renderer : Ext.util.Format.numberRenderer('0,000.00'),
				fieldLabel : 'Total Amount'
			}]
		}],
		columns : [{
			text : 'Unmasked SSN',
			dataIndex : 'unmaskedSSN',
			minWidth : 100,
			hidden : true,
			hideable: false,
			flex : 1
		}, {
			text : 'Sent',
			dataIndex : 'isSent',
			minWidth : 100,
			hidden : true
		}, {
			text : 'psPaymentId',
			dataIndex : 'psPaymentId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'DD Effective Date',
			dataIndex : 'ddEffectiveDate',
			flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Check #',
			dataIndex : 'checkNumber',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Employee',
			dataIndex : 'empName',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Employee #',
			dataIndex : 'ssn',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Cust #',
			dataIndex : 'amCustomerNumber',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Inv Grp',
			dataIndex : 'invoiceGroupId',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Invoice Numbers',
			dataIndex : 'invoiceIds',
			flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Batch #',
			dataIndex : 'batchIds',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Check Date',
			dataIndex : 'checkDate',
			flex : 1,
			minWidth : 100,
			filterField : true

		}, {
			text : 'Check Amount',
			dataIndex : 'checkAmount',
			flex : 1,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0,000.00'),
			filterField : true
		}],
		bind : {
			store : '{directDepositAutomationList}'
		},
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'directDepositAfterViewRender'
	}
});