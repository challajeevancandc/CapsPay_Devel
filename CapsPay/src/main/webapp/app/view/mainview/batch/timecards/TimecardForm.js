/**
 * Batch - Timecard form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.TimecardForm', {
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextField' ],
	xtype : 'batch-timecardform',
	bodyPadding : 5,
	autoScroll : true,
	layout : {
		type : 'hbox',
		pack : 'start'
	},

	dockedItems : [ {
		xtype : 'toolbar',
		dock : 'top',
		enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [ {
			text : 'Save',
			handler : 'onSaveBtnClick',
			iconCls : 'save-icon',
			reference : 'tbSaveBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbSaveBtnSep'
		}, {
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbClearBtnSep'
		}, {
			text : 'Employee',
			handler : 'onEmployeeBtnClick',
			reference : 'tbEmployeeBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbEmployeeBtnSep'
		}, {
			text : 'Eor-Emp',
			handler : 'onEorEmployeeBtnClick',
			reference : 'tbEorEmployeeBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbEorEmployeeBtnSep'
		}, {
			text : 'Match',
			handler : 'onMatchBtnClick',
			reference : 'tbMatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbMatchBtnSep'
		}, {
			text : 'Compute Batch',
			handler : 'onComputeBatchBtnClick',
			iconCls : 'compute-icon',
			reference : 'tbComputeBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbComputeBatchBtnSep'
		}, {
			text : 'Compute ALL',
			handler : 'onComputeAllBtnClick',
			iconCls : 'compute-icon',
			reference : 'tbComputeAllBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbComputeAllBtnSep'
		},{
			text : 'Reject Batch',
			handler : 'onRejectBatchBtnClick',
			reference : 'tbRejectBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbRejectBatchBtnSep'
		}, {
			text : 'Calc Billing',
			handler : 'onCalcBillingBtnClick',
			reference : 'tbCalcBillingBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbCalcBillingSep'
		}, {
			text : 'TC Rpt',
			handler : 'onTCReportBtnClick',
			iconCls : 'table-icon',
			reference : 'tbTCReportBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbTCReportBtnSep'
		}, {
			text : 'Audit Rpt',
			handler : 'onAuditReportBtnClick',
			reference : 'tbAuditReportBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbAuditReportBtnSep'
		}, {
			text : 'PointZero',
			handler : 'onPointZeroBtnClick',
			iconCls : 'pt-zero-icon',
			reference : 'tbPointZeroBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbPointZeroBtnSep'
		}, {
			text : 'Pre-Invoice',
			handler : 'onPreInvoiceBtnClick',
			reference : 'tbPreInvoiceBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbPreInvoiceBtnSep'
		},{
			text : 'Display Reports',
			handler : 'onDisplayReportBtnClick',
			reference : 'tbDisplayReportBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbDisplayReportBtnSep'
		}, {
			text : 'Approve Batch',
			handler : 'onApproveBatchBtnClick',
			iconCls : 'accept-icon',
			reference : 'tbApproveBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbApproveBatchBtnSep'
		}, {
			text : 'ReOpen Batch',
			handler : 'onReOpenBatchBtnClick',
			reference : 'tbReOpenBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbReOpenBatchBtnSep'
		}, {
			text : 'Received By Caps',
			handler : 'onReceivedByCapsBtnClick',
			reference : 'tbReceivedByCapsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbReceivedByCapsBtnSep'
		}, {
			text : 'Review Batch',
			handler : 'onReviewBatchBtnClick',
			reference : 'reviewBatchBtn'
		} ]
	} ],
	defaults : {
		xtype : 'customtextfield',
		labelAlign : 'top',
		labelSeparator : '',
		margin : '0 0 0 10'
	},
	items : [ {
		fieldLabel : 'Last Name',
		maxLength : 45,
		maxWidth : 150,
		width : '20%',
		name : 'lastName',
		reference : 'lastName'
	}, {
		fieldLabel : 'First Name',
		maxLength : 45,
		maxWidth : 150,
		width : '20%',
		name : 'firstName',
		reference : 'firstName'
	}, {
		fieldLabel : 'SSN',
		maxLength : 9,
		maxWidth : 100,
		width : '20%',
		name : 'ssn',
		reference : 'ssn'
	}, {
		xtype : 'fieldcontainer',
		layout : 'vbox',
		fieldLabel : 'dummy',
		labelStyle : 'visibility:hidden;',
		items : [ {
			xtype : 'button',
			text : 'Lookup Employee',
			reference : 'lookupEmployeeBtn',
			handler : 'onLookupEmployeeBtnClick'
		} ]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Occ Code',
		valueField : 'occupationId',
		displayField : 'occupationCode',
		queryMode : 'local',
		maxWidth : 150,
		width : '20%',
		name : 'contractUnionScheduleOccupationId',
		reference : 'occupationCodeCmb',
		bind : {
			store : '{occupationCodeList}'
		}
	}, {
		xtype : 'fieldcontainer',
		layout : 'vbox',
		fieldLabel : 'dummy',
		labelStyle : 'visibility:hidden;',
		items : [ {
			xtype : 'button',
			text : 'Save',
			handler : 'onTimecardSaveBtnClick',
			reference : 'formSaveBtn'
		} ]
	}, {
		fieldLabel : 'Check Memo',
		maxLength : 45,
		maxWidth : 150,
		width : '20%',
		name : 'checkMemo',
		reference : 'checkMemoTxt'
		
	}, {
		xtype : 'fieldcontainer',
		layout : 'vbox',
		fieldLabel : 'dummy',
		labelStyle : 'visibility:hidden;',
		items : [ {
			xtype : 'button',
			text : 'Show Errors',
			reference : 'showErrorsBtn',
			handler : 'onShowErrorsBtnClick'
		} ]
	} ]
});