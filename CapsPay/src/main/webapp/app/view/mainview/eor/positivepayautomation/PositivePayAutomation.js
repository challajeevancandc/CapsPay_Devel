/**
 * Main's EOR - PositivePayAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.positivepayautomation.PositivePayAutomation', {
	extend : 'Ext.container.Container',
	xtype : 'eor-positivepayautomation',
	title : 'Positive Pay Automation',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.positivepayautomation.PositivePayAutomationModel', 'CapsPay.view.mainview.eor.positivepayautomation.PositivePayAutomationController', 'Ext.grid.plugin.CellEditing'],
	controller : 'eor-positivepayautomation-viewctrl',
	viewModel : {
		type : 'eor-positivepayautomation-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'positivePayAutomationGrid',
	formReference : 'positivePayAutomationForm',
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
		reference : 'positivePayAutomationGrid',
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
			}, {
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				labelWidth : 90,
				maxWidth : 200,
				margin : '0 0 0 10',
				format : 'Y-m-d',
				name : 'effectiveDate',
				reference : 'effectiveDate'
			}, {
				xtype : 'button',
				text : 'Generate Positive Pay File',
				margin : '0 0 0 10',
				reference : 'generatePositivePayFilebtn',
				listeners : {
					click : 'onGeneratePositivePayFileBtnClick'
				}
			}]
		}],
		selType : 'checkboxmodel',
		selModel : {
			checkOnly : true,
			mode : "MULTI",
			listeners: {
	            select: 'onGridCheckBoxSelect',
	            deselect: 'onGridCheckBoxSelect'
	        }
		},
		// for paging
		enablePaging : {
			storeName : '{positivePayAutomationList}'
		},
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'bottom',
			layout : 'hbox',
			style : 'background-color:white;',
			padding : '5 0 0 0',
			items : [{
				xtype : 'displayfield',
				reference : 'posTotalAmount',
				labelStyle : 'font-weight : bold',
				labelWidth : 95,
				renderer : Ext.util.Format.numberRenderer('0,000.00'),
				fieldLabel : 'Total Amount'
			}]
		}],
		columns : [{
			text : 'Inv Grp',
			dataIndex : 'invoiceGroupId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'psPaymentId',
			dataIndex : 'psPaymentId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Employee #',
			dataIndex : 'ssn',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Check #',
			dataIndex : 'checkNumber',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Check Amount',
			dataIndex : 'checkAmount',
			flex : 1,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0,000.00'),
			filterField : true
		}, /*{
			text : 'Check Date',
			dataIndex : 'checkDate',
			minWidth : 100,
			flex : 1,
			filterField : true
		},*/ {
			text : 'Payee Name',
			dataIndex : 'employeeName',
			minWidth : 200,
			flex : 1,
			filterField : true
		} /*
			 * , { text : 'Bank Account Number', dataIndex : 'employeeBankAccountNumber', minWidth : 100, flex : 1, filterField : true },{ text : 'Bank Route Number', dataIndex : 'employeeBankRouteNumber', minWidth : 100, flex : 1, filterField : true }
			 */],
		bind : {
			store : '{positivePayAutomationList}'
		},
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'positivePayAfterViewRender'
	}
});