/**
 * Main's EOR - PositivePayFileAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.positivepayfileautomation.PositivePayFileAutomation', {
	extend : 'Ext.container.Container',
	xtype : 'eor-positivepayfileautomation',
	title : 'Positive Pay File Automation',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.positivepayfileautomation.PositivePayFileAutomationModel', 'CapsPay.view.mainview.eor.positivepayfileautomation.PositivePayFileAutomationController', 'Ext.grid.plugin.CellEditing'],
	controller : 'eor-positivepayfileautomation-viewctrl',
	viewModel : {
		type : 'eor-positivepayfileautomation-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'positivePayFileAutomationGrid',
	formReference : 'positivePayFileAutomationForm',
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
		reference : 'positivePayFileAutomationGrid',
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
			},{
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
		selType:'checkboxmodel',
		selModel: {
            checkOnly: true,
            mode: "MULTI"
        },
		// for paging
		enablePaging : {
			storeName : '{positivePayFileAutomationList}'
		},
		columns : [{
			text : 'Employee Route Number',
			dataIndex : 'employerBankRouteNumber',
			minWidth : 100,
			flex : 1,
			filterField : true,
			hidden : true
		},{
			text : 'Bank Account Number',
			dataIndex : 'bankAccountNumber',
			minWidth : 100,
			flex : 1,
			filterField : true
		},{
			text : 'Bank Route Number',
			dataIndex : 'bankRouteNumber',
			minWidth : 100,
			flex : 1,
			filterField : true
		},{
			text : 'Eor Name',
			dataIndex : 'eorName',
			minWidth : 100,
			flex : 1,
			filterField : true
		},{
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
			filterField : true
		},{
			text : 'Check Date',
			dataIndex : 'checkDate',
			minWidth : 100,
			flex : 1,
			filterField : true
		},{
			text : 'Payment Type',
			dataIndex : 'paymentType',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Payee Name',
			dataIndex : 'employeeName',
			minWidth : 200,
			flex : 1,
			filterField : true
		}/*{
			text : 'Batch #',
			dataIndex : 'batchId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Employee #',
			dataIndex : 'ssn',
			minWidth : 100,
			flex : 1,
//			filterField : true,
			hidden : true
		}, {
			text : 'Cust #',
			dataIndex : 'amCustomerNumber',
			minWidth : 100,
			flex : 1,
//			filterField : true,
			hidden : true
		}, {
			text : 'Inv Grp',
			dataIndex : 'invoiceGroupId',
			minWidth : 100,
			flex : 1,
//			filterField : true,
			hidden : true
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceId',
			flex : 1,
			minWidth : 100,
//			filterField : true,
			hidden : true
		}*/],
		bind : { 
			store : '{positivePayFileAutomationList}'
		}, 
		flex : 1,
		split : true
	}],
	listeners : {
		afterrender : 'positivePayFileAfterViewRender'
	}
});