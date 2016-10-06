/**
 * Main -> EOR - Invoice form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.InvoiceForm', {
	extend : 'Ext.form.Panel',
	xtype : 'main-eor-invoiceform',
	autoScroll : true,
	bodyPadding : 10,

	layout : {
		type : 'column'
	},
	defaults : {
		margin : '0 0 0 10'
	},
	items : [{
		columnWidth : 0.10,
		xtype : 'container',
		maxWidth : 100,
		defaults : {
			labelSeparator : '',
			labelAlign : 'top'
		},
		items : [{
			xtype : 'datefield',
			fieldLabel : 'Invoice Date',
			allowBlank : false,
			width : '100%',
			maxWidth : 220,
			maxLength : 10,
			format : Helper.getDefaultDateFormat(),// 'm/d/Y',
			value : Ext.util.Format.date(new Date(), 'm-d-Y'),
			name : 'payDate'
		}]
	}, {
		columnWidth : 0.20,
		xtype : 'container',
		maxWidth : 200,
		defaults : {
			labelAlign : 'top',
			labelSeparator : '',
			width : '100%',
			maxWidth : 200
		},
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Report Printer',
			valueField : 'printerId',
			displayField : 'printerName',
			queryMode : 'local',
			bind : {
				store : '{reportPrinterList}'
			},
			reference : 'cmbReportPrinter',
			name : 'reportPrinterId'
		}]
	}, {
		columnWidth : 0.20,
		xtype : 'container',
		maxWidth : 200,
		defaults : {
			labelAlign : 'top',
			maxWidth : 200,
			labelSeparator : '',
			width : '100%'
		},
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Check Printer',
			valueField : 'printerId',
			displayField : 'printerName',
			queryMode : 'local',
			reference : 'cmbCheckPrinter',
			bind : {
				store : '{checkPrinterList}'
			},
			name : 'printerId'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Check Sort Order',
			valueField : 'checkSortOrder',
			displayField : 'description',
			queryMode : 'local',
			// forceSelection : true,
			value : 'Last, First',
			reference : 'cmbCheckSortOrder',
			bind : {
				store : '{checkSortOrderList}'
			},
			name : 'checkSortOrder'
		}]
	}, {
		columnWidth : 0.20,
		xtype : 'container',
		maxWidth : 300,
		defaults : {
			labelAlign : 'top',
			width : '100%',
			labelSeparator : '',
			maxWidth : 300
		},
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Bank Account',
			valueField : 'bankAccountId',
			displayField : 'bankName',
			queryMode : 'local',
			reference : 'cmbBankName',
			listConfig : {
				minWidth : 500
			},
			bind : {
				store : '{bankAccountList}'
			},
			name : 'bankId'
		}]
	}, {
		columnWidth : 0.10,
		xtype : 'container',
		items : [{
			xtype : 'button',
			text : 'Show Errors/Warnings',
			margin : '25 0 0 0',
			disabled : true,
			reference : 'btnShowErrorWarnings',
			handler : 'onShowErrorWarningsBtnClick'
		}]
	},{
		columnWidth : 0.10,
		xtype : 'container',
		maxWidth : 150,
		defaults : {
			labelAlign : 'top',
			width : '100%'
		},
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Approved UserId',
			reference : 'approvedUserId',
			hidden : true
		}]
	},{
		columnWidth : 0.20,
		xtype : 'container',
		maxWidth : 200,
		defaults : {
			labelAlign : 'top',
			width : '100%'
		},
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Approved Date',
			reference : 'approvedDate',
			hidden : true
		}]
	}]

});