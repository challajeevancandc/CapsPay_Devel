/**
 * Main's EOR - InvoiceBalance view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicebalance.InvoiceBalance', {
	extend : 'Ext.container.Container',
	xtype : 'eor-invoicebalance',
	title : 'Invoice Balance',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceController', 'CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceModel',
			'CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceForm', 'CapsPay.model.eor.InvoiceBalance'],
	controller : 'eor-invoicebalance-viewctrl',
	viewModel : {
		type : 'eor-invoicebalance-viewmodel'
	},
	formReference : 'invoiceBalanceForm',
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		tbar : [{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype : 'numberfield',
				fieldLabel : 'Invoice #',
				reference : 'invoiceNumber',
				minValue : 0,
				labelWidth : 80,
				maxWidth : 200,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				name : 'invoiceNumber',
				listeners : {
					specialkey : 'onEnterClick'
				}
			}, {
				xtype : 'button',
				text : 'Search',
				margin : '0 0 0 10',
				reference : 'invoiceSearchbtn',
				handler : 'onInvoiceSearchBtnClick'
			}, {
				xtype : 'button',
				text : 'Save',
				margin : '0 0 0 10',
				disabled : true,
				reference : 'invoiceSavebtn',
				handler : 'onInvoiceSaveBtnClick'
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				reference : 'invoiceClearBtn',
				handler : 'onInvoiceClearBtnClick'
			}]
		}],
		xtype : 'eor-invoicebalanceform',
		region : 'center',		
		title : 'Invoice Balance',
		url : 'invoiceBalanceController/updateInvoiceBalance',
		header : false,
		permissionType : 'InvoiceBalance',
		reference : 'invoiceBalanceForm'
	}]
});