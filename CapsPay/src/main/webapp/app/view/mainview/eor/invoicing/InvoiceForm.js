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
		type : 'hbox'
	},
	defaults : {
		margin : '5 0 0 10',
		labelSeparator : '',
		labelAlign : 'top'
	},
	items : [
		{
			xtype : 'container',
			type : 'vbox',
			defaults : {
				labelAlign : 'top',
				maxWidth : 170,
				labelSeparator : '',
				width : '100%'
			},	
			items : [{
			xtype : 'datefield',
			fieldLabel : 'Invoice Date',
			allowBlank : false,
			maxWidth : 100,
			maxLength : 10,
			format : Helper.getDefaultDateFormat(),// 'm/d/Y',
			value : Ext.util.Format.date(new Date(), 'm-d-Y'),
			name : 'payDate'
			}, {
			xtype : 'datefield',
			fieldLabel : 'DD Effective Date',
			maxWidth : 100,
			maxLength : 10,
				// forceSelection : true,
			minValue : new Date(), 
			format : Helper.getDefaultDateFormat(),// 'm/d/Y',
			value : Ext.Date.add(new Date(), Ext.Date.DAY, 1),
			name : 'ddEffectiveDate',
			reference : 'ddEffectiveDate'
			}] },
			{
			xtype : 'container',
			type : 'vbox',
			defaults : {
			labelAlign : 'top',
			maxWidth : 170,
			labelSeparator : '',
			width : '100%'
			},
	items: [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Report Printer',
			valueField : 'printerId',
			displayField : 'printerName',
			queryMode : 'local',
			maxWidth : 150,
			bind : {
						store : '{reportPrinterList}'
					},
			reference : 'cmbReportPrinter',
			name : 'reportPrinterId'
	},{
			xtype : 'button',
			text : 'Update',
			maxWidth : 100,
			maxLength : 10,
			margin : '25 0 0 10',
			disabled : true,
			id : 'btnAddDDEffectiveDate',
			reference : 'btnAddDDEffectiveDate',
			handler : 'onAddDDEffectiveDateBtnClick'
	}]},{
			xtype : 'container',
			type : 'vbox',
			defaults : {
			labelAlign : 'top',
			maxWidth : 170,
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
			value : 'LastFirst',
			reference : 'cmbCheckSortOrder',
			bind : {
					store : '{checkSortOrderList}'
					},
			name : 'checkSortOrder'
			}]
	},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Bank Account',
			valueField : 'bankAccountId',
			displayField : 'bankName',
			queryMode : 'local',
			maxWidth : 250,
			reference : 'cmbBankName',
			listConfig : {
			minWidth : 500
			},
			bind : {
				store : '{bankAccountList}'
					},
			name : 'bankId'
	},{
			xtype : 'button',
			text : 'Show Errors/Warnings',
			margin : '25 0 0 10',
			disabled : true,
			reference : 'btnShowErrorWarnings',
			handler : 'onShowErrorWarningsBtnClick'
	},{
            xtype : 'combo',
            selectOnFocus : true,
            allowBlank : false,
            fieldLabel : 'Approval Status',
       		valueField : 'approvalStatus',
            displayField : 'approvalStatusDescpription',
            queryMode : 'local',
            maxWidth : 250,
            bind : {
		            store : '{approvalStatusComboList}'
				      },
			reference : 'cmbApprovalStatus',
			name : 'approvalStatus'
   	},{
		     xtype : 'datefield',
		     fieldLabel : 'Check Print Date',
		     //allowBlank : false,
		     width : '25%',
		     maxWidth : 100,
		     maxLength : 10,
		     format : Helper.getDefaultDateFormat(),
		    // minValue : (new Date() < 12) ? new Date() : new Date()+1,
			 minValue : new Date(),
			 disabledDays:  [0, 6],
		     //value : new Date(),
            // minValue: Ext.Date.parse('12:00:00 AM', 'h:i:s A'),
            // maxValue: Ext.Date.parse('5:00:00 PM', 'h:i:s P'),
		     reference : 'checkPrintDate',
		     name : 'checkPrintDate',
			 listeners:{
				afterrender:'onDateAfterRender'
			}
    },{
			 xtype : 'checkbox',
			 fieldLabel : 'Auto Mode',
		     width : '10%',
			 maxWidth: 150,
			 checked : true,
			 inputValue : 1,
			 uncheckedValue : 0,
			 name : 'isAutoMode',
			 reference : 'isAutoMode',
			 handler : 'onIsAutoModeSelect'
	},{
	          xtype : 'button',
		      text : 'Save Auto',
		      maxWidth : 100,
		      maxLength : 10,
		      margin : '25 0 0 10',
		      disabled : true,
		      id : 'btnInvSaveAuto',
		      reference : 'btnInvSaveAuto',
		      handler : 'onSaveAutoClick'
    },{
			  xtype : 'displayfield',
			  fieldLabel : 'Approved UserId',
			  reference : 'approvedUserId',
			  hidden : true
	},{
			  xtype : 'displayfield',
			  fieldLabel : 'Approved Date',
			  reference : 'approvedDate',
			  hidden : true
			}]

});