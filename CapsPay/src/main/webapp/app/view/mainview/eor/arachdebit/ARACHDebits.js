/**
 * Main's EOR - ARACHDebits view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.arachdebit.ARACHDebits', {
	extend : 'Ext.container.Container',
	xtype : 'eor-arachdebit',
	title : 'A/R ACH Debits And Credits',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.arachdebit.ARACHDebitsModel', 'CapsPay.view.mainview.eor.arachdebit.ARACHDebitsController', 'Ext.grid.plugin.CellEditing'],
	controller : 'eor-arachdebit-viewctrl',
	viewModel : {
		type : 'eor-arachdebit-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'arACHDebitsGrid',
	formReference : 'arACHDebitsForm',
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
		reference : 'arACHDebitsGrid',
		dockedItems : [{
			xtype : 'form',
			border : false,
			bodyPadding : 5,
			dock : 'top',
			layout : 'column',
			reference : 'panelARACHDebitSearch',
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
				columnWidth : .28,
				maxWidth : 270,
				defaults : {
					labelSeparator : '',
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'ACH Debit Processing - Special Requirements',
					reference : 'consolidateACHDebit',
					labelWidth : 250,
					name : 'isACHDebitSpecialRequirements',
					listeners : {
						change : 'onARACHDebitInvoiceSearchBtnClick'
					}
				}/*, {
					xtype : 'checkbox',
					fieldLabel : 'Payment On Hold',
					reference : 'paymentOnHold',
					labelWidth : 250,
					name : 'isPaymentOnHold'
				}*/]
			}, {
				columnWidth : .25,
				maxWidth : 240,
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Invoice Date From',
					format : Helper.getDefaultDateFormat(),
					name : 'invoiceDateFrom',
					labelWidth : 110,
					reference : 'invoiceDateFrom',
					listeners : {
						change : 'onARACHDebitInvoiceSearchBtnClick'
					}
				}, {
					xtype : 'datefield',
					fieldLabel : 'Invoice Date To',
					format : Helper.getDefaultDateFormat(),
					name : 'invoiceDateTo',
					labelWidth : 110,
					reference : 'invoiceDateTo',
					listeners : {
						change : 'onARACHDebitInvoiceSearchBtnClick'
					}
				}]
			}, {
				columnWidth : .25,
				maxWidth : 260,
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Payment Due Date From',
					format : Helper.getDefaultDateFormat(),
					labelWidth : 140,
					name : 'paymentDueDateFrom',
					reference : 'paymentDueDateFrom',
					listeners : {
						change : 'onARACHDebitInvoiceSearchBtnClick'
					}
				}, {
					xtype : 'datefield',
					fieldLabel : 'Payment Due Date To',
					format : Helper.getDefaultDateFormat(),
					labelWidth : 140,
					name : 'paymentDueDateTo',
					reference : 'paymentDueDateTo',
					listeners : {
						change : 'onARACHDebitInvoiceSearchBtnClick'
					}
				}]
			}, {
				columnWidth : .15,
				maxWidth : 160,
				items : [{
					xtype : 'button',
					text : 'Generate A/R ACH Debit'/*,
					handler : 'onGenerateARACHDebitBtnClick'*/
				}]
			}]
		}],
		selType : 'checkboxmodel',
		selModel : {
			checkOnly : true,
			mode : "MULTI"
		},
		columns : [{
			text : 'clientId',
			dataIndex : 'clientId',
			minWidth : 100,
			hidden : true
		},{
			text : 'Inv Grp',
			dataIndex : 'invoiceGroupId',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Invoice Number',
			dataIndex : 'invoiceNumber',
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
			text : 'Client Name',
			dataIndex : 'clientName',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Credit Terms',
			dataIndex : 'creditTerms',
			flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Invoice Date',
			dataIndex : 'payDate',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Payment Due Date',
			dataIndex : 'paymentDueOn',
			flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Invoice Total',
			dataIndex : 'invoiceTotal',
			flex : 1,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0,000.00'),
			filterField : true
		}, {
			text : 'Invoice Balance',
			dataIndex : 'invoiceBalance',
			flex : 1,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0,000.00'),
			filterField : true
		}, {
			text : 'Routing Code',
			dataIndex : 'bankRoute',
			flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Bank Account',
			dataIndex : 'bankAccount',
			flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Comments',
			dataIndex : 'comments',
			flex : 1,
			minWidth : 100,
			filterField : true
		}],
		bind : {
			store : '{arACHDebitsInvoiceList}'
		},
		flex : 1,
		split : true
	}]
});