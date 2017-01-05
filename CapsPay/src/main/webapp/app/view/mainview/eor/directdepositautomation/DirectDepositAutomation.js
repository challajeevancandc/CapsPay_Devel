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
			storeName : '{directDepositAutomationList}'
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
			store : '{directDepositAutomationList}'
		}, 
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'directDepositAfterViewRender'
	}
});