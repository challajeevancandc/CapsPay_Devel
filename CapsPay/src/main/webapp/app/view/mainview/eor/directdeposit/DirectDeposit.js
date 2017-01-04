/**
 * Main's EOR - DirectDeposit view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.directdeposit.DirectDeposit', {
	extend : 'Ext.container.Container',
	xtype : 'eor-directdeposit',
	title : 'Direct Deposit',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.directdeposit.DirectDepositModel', 'CapsPay.view.mainview.eor.directdeposit.DirectDepositController', 'Ext.grid.plugin.CellEditing'],
	controller : 'eor-directdeposit-viewctrl',
	viewModel : {
		type : 'eor-directdeposit-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'directdepositGrid',
	formReference : 'directdepositForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		region : 'center',
		reference : 'directdepositGrid',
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
				name : 'bankId',
				listeners : { 
					select : 'onBankSelect' 
				}
			}, {
				xtype : 'button',
				text : 'Generate DD File',
				margin : '0 0 0 10',
				reference : 'generateDDFilebtn',
				listeners : {
					click : 'onGenerateDDFileBtnClick' 
				} 
			}]
		}],
		
		enableDDCellEditing : true,		
		selType:'checkboxmodel',
        selModel: {
            checkOnly: true,
            mode: "MULTI"
        },
		// for paging
		enablePaging : {
			storeName : '{directDepositList}'
		},
		columns : [{
			text : 'Check #',
			dataIndex : 'checkNumber',
			minWidth : 100
		}, {
			text : 'Employee',
			dataIndex : 'employeeName',
			minWidth : 100
		}, {
			text : 'Employee #',
			dataIndex : 'ssn',
			minWidth : 100
		}, {
			text : 'Cust #',
			dataIndex : 'customerNumber',
			minWidth : 100
		}, {
			text : 'Inv Grp',
			dataIndex : 'invoiceGroupId',
			minWidth : 100
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceId',
			minWidth : 100
		}, {
			text : 'Batch #',
			dataIndex : 'batchId',
			minWidth : 100
		}, {
			text : 'Check Amount',
			dataIndex : 'checkAmount',
			minWidth : 100
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			minWidth : 100,
			editor : {
				xtype : 'datefield',
				allowBlank : false,
				format : 'Y-m-d',
				submitFormat : 'Y-m-d',
				name : 'effectiveDate'
			}
		}],
		bind : { 
			store : '{directDepositList}'
		}, 
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'directDepositAfterViewRender'
	}
});