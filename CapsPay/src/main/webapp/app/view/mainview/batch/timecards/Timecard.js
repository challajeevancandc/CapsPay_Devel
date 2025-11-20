/**
 * Batch - Timecards detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.Timecard', {
	extend : 'Ext.container.Container',
	xtype : 'batch-timecard',
	title : 'Timecards',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.batch.timecards.TimecardController', 'CapsPay.view.mainview.batch.timecards.TimecardModel', 'CapsPay.view.mainview.batch.timecards.TimecardForm', 'CapsPay.view.common.CustomGrid',
		'Ext.grid.plugin.CellEditing'],
	controller : 'batch-timecard-viewctrl',
	viewModel : {
		type : 'batch-timecard-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'timecardGrid',
	formReference : 'timecardForm',

	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		enablePGCellEditing : true,
		viewConfig : {
			enableTextSelection:true,
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isErrored') === 1 && !Helper.isClientUser()) {
					return 'bw-grid-adjustment-cp';
				}
				if (record.get('isErrored') === 5 && !Helper.isClientUser()) {
					return 'bw-grid-cp';
				}
				if (record.get('batchType') == 'Adjustment' || record.get('batchType') == "Reissue-Checks") {
					if (record.get('isChecksPrinted') === 1) {
						return 'bw-grid-adjustment-cp';
					} else {
						return 'bw-grid-adjustment';
					}
				} else {
					if (record.get('isChecksPrinted') === 1) {
						return 'bw-grid-cp';
					} else if (!Helper.isClientUser() && (record.get('isChecksPrinted') === null || record.get('isChecksPrinted') === 0) && (record.get('isTimecardWarnings') === 1 || record.get('isFlagged') === 1)) {
						return 'bw-grid-adjustment-warnings';
					} else {
						return 'bw-grid-open';
					}
				}
			}
		},
		titleBatchStatus : ' ',
		reference : 'timecardGrid',
		itemId : 'timecardGridItemId',
		selModel : {
			mode : 'MULTI'
		},
		dockedItems : [{
			xtype : 'toolbar',
			// enableOverflow : true,
			dock : 'top',
			defaults : {
				xtype : 'displayfield',
				labelSeparator : '',
				labelAlign : 'top',
				margin : '0 0 0 20'
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Notes',
				reference : 'cbNotes'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Flagged',
				reference : 'cbFlagged'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Errors',
				reference : 'cbErrors'
			}, {
				xtype : 'fieldcontainer',
				layout : 'vbox',
				fieldLabel : 'dummy',
				reference : 'saerchField',
				labelStyle : 'visibility:hidden;',
				items : [{
					xtype : 'button',
					text : 'Search',
					reference : 'btnSearch',
					handler : 'onSearchBtnClick'
				}]
			}, {
                fieldLabel : 'Expected TC',
                reference : 'dspExpectedTimecards'
            }, {
				fieldLabel : 'Total TC',
				reference : 'dspTimecards'
			}, {
				fieldLabel : 'Flagged',
				reference : 'dspFlagged'
			}, {
				fieldLabel : 'Errors',
				reference : 'dspErrors'
			}, {
				fieldLabel : 'Warnings',
				reference : 'dspWarnings'
			}, {
				fieldLabel : 'Total Gross',
				reference : 'dspTotalGross'
			}, {
				fieldLabel : 'Total Estimated',
				reference : 'dspTotalEstimated'
			}, {
                fieldLabel : 'Expected Gross',
                reference : 'dspExpectedGross'
            }, {
				fieldLabel : 'Due Date',
				reference : 'dspDueDate'
			}, {
				fieldLabel : 'Created Date',
				reference : 'dspCreatedDate'
			}, {
				xtype : 'fieldcontainer',
				width: 450,
				height: 50,
				layout: {
					type: 'column',
					alignItems: 'stretch'
				},items : [{
					xtype : 'button',
					margin : '2 0 0 5',
					text : 'Payroll Batch',
					reference : 'btnPayrollBatch',
					handler : 'onPayrollBatchBtnClick'
				},{
					xtype : 'button',
					margin : '2 0 0 5',
					text : 'Review Uploaded File',
					reference : 'btnTcReviewBatch',
					handler : 'onTcReviewBatchBtnClick'
				},{
					xtype : 'button',
					margin : '2 0 0 5',
					text : 'Automation Ingestion Report',
					reference : 'btnAutomation',
					handler : 'onAutomationTimecardReport'
				},{
					xtype : 'button',
					margin : '2 0 0 5',
					text : 'Upload Timecard',
					iconCls: 'x-fa fa-upload',
					reference : 'uploadTimecardBtn',
					itemId : 'isUploadTimecardBtn',
					handler : 'onUploadTimecardBtnClick'
				},{
					xtype : 'button',
					margin : '2 0 0 5',
					text : 'Review Uploaded File',
					iconCls: 'x-fa fa-download',
					hidden : true,
					reference : 'importFileBtn',
					itemId : 'isimportFileBtn',
					handler : 'onimportFileBtnClick'
				}]
			}, {
				fieldLabel : 'Payroll Source',
				hidden : true,
				reference : 'dsppayrollSource'
			}, {
				fieldLabel : 'Batch Status',
				hidden : true,
				reference : 'hiddenBatchStatus'
			}, {
				fieldLabel : 'Batch Total Gross',
				hidden : true,
				reference : 'batchTotalGross'
			}, {
				fieldLabel : 'Batch Total Estimated Gross',
				hidden : true,
				reference : 'batchTotalEstimatedGross'
			}]
		}],
		enablePaging : {
			storeName : '{timecardList}',
			buttons : [{
				xtype : 'button',
				text : 'New Timecard',
				iconCls : 'addTimecard-icon',
				handler : 'onNewTimecardBtnClick',
				reference : 'newTimecardBtn'
			},
			/*
			 * { xtype : 'tbseparator', reference : 'newTimecardBtnSep' },
			 */
			{
				xtype : 'button',
				text : 'New Hour Card',
				iconCls : 'addTimecard-icon',
				handler : 'onNewHourcardBtnClick',
				reference : 'newHourcardBtn'
			},			
			{
				xtype : 'button',
				text : 'Clone Timecard',
				iconCls : 'unions-icon',
				disabled : true,
				handler : 'onCloneTimecardBtnClick',
				reference : 'cloneTimecardBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'newHourcardBtnSep' },
			 */

			{
				xtype : 'button',
				text : 'Edit Timecard',
				iconCls : 'editTimecard-icon',
				handler : 'onEditTimecardBtnClick',
				reference : 'editTimecardBtn'
			},
			/*
			 * { xtype : 'tbseparator', reference : 'editTimecardBtnSep' },
			 */
			{
				xtype : 'button',
				text : 'Delete Timecard',
				iconCls : 'deleteTimecard-icon',
				handler : 'onDeleteTimecardBtnClick',
				reference : 'deleteTimecardBtn'
			},
			{
				xtype : 'button',
				text : 'Save PaidGross',
				iconCls : 'unions-icon',
				disabled: true,
				hidden: true,
				handler : 'onSavePaidGrossBtnClick',
				reference : 'savePaidGrossBtn',
				itemId : 'savePaidGrossBtn'
			},
			/*
			 * { xtype : 'tbseparator', reference : 'deleteTimecardBtnSep' },
			 */

			{
				xtype : 'button',
				text : 'Notes',
				iconCls : 'note-icon',
				handler : 'onNotesBtnClick',
				reference : 'notesBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'notesBtnSep' },
			 */
			{
				text : 'Refresh List',
				handler : 'onRefreshBtnClick',
				iconCls: 'x-fa fa-refresh color-green small-btn-font-size',
				reference : 'refreshBtn'
			}, {
				xtype : 'button',
				text : 'Move Cards',
				handler : 'onMoveCardsBtnClick',
				reference : 'moveCardsBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'moveCardsBtnSep' },
			 */

			{
				xtype : 'button',
				text : 'Change Location',
				handler : 'onChangeLocationBtnClick',
				reference : 'changeLocationBtn'
			}
			/*
			 * , { xtype : 'tbseparator', reference : 'changeLocationBtnSep' }
			 */

			]
		},

		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'BatchId',
			minWidth : 150,
			hidden : true,
			dataIndex : 'batchId',
			filterField : true
		}, {
			text : 'clientEmployeeId',
			minWidth : 150,
			hidden : true,
			dataIndex : 'clientEmployeeId',
			filterField : true
		}, {
			text : 'ProjectEmployeeId',
			minWidth : 150,
			hidden : true,
			dataIndex : 'projectEmployeeId',
			filterField : true
		}, {
			text : 'OccupationId',
			minWidth : 150,
			hidden : true,
			dataIndex : 'occupationId',
			filterField : true
		}, {
			text : 'Timecard Header Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'timecardHeaderId',
			filterField : true
		}, {
			text : 'EorEmployeeId',
			minWidth : 120,
			hidden : true,
			dataIndex : 'eorEmployeeId',
			filterField : true
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Last Name',
			minWidth : 100,
			flex : 1,
			dataIndex : 'lastName',
			filterField : true
		}, {
			text : 'First Name',
			minWidth : 100,
			flex : 1,
			dataIndex : 'firstName',
			filterField : true
		}, {
			text : 'EOR Status',
			minWidth : 100,
			flex : 1,
			dataIndex : 'eorStatus',
			filterField : true
		}, {
			text : 'Corporation',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'corpName',
			reference : 'corpNameColumn',
			filterField : true
		}, {
			text : 'SSN',
			minWidth : 100,
			flex : 1,
			dataIndex : 'ssn',
			filterField : true
		}, {
			text : 'Alternate Id',
			minWidth : 100,
			flex : 1,
			dataIndex : 'clientEmployeeAlternateID',
			reference : 'clientEmpAlternateIDColumn',
			filterField : true,
			renderer: function(value) {
				return (value == 0 || value == null) ? '' : value;
			}
		}, {
			text : 'Pay Freq',
			minWidth : 100,
			hidden : true,
			dataIndex : 'payFrequency',
			filterField : true
		}, {
			text : 'Work Period',
			minWidth : 100,
			hidden : true,
			dataIndex : 'workPeriod',
			filterField : true
		}, {
			text : 'Start of Week',
			minWidth : 100,
			dataIndex : 'startOfWeek',
			filterField : true
		}, {
			text : 'Union',
			minWidth : 100,
			dataIndex : 'unions',
			filterField : true
		}, {
			text : 'Occ Code',
			minWidth : 100,
			dataIndex : 'occupationCode',
			filterField : true
		}, {
			text : 'Job Title',
			minWidth : 150,
			dataIndex : 'jobTitle',
			filterField : true
		}, {
			text : 'Location',
			minWidth : 120,
			hidden : true,
			dataIndex : 'workLocation',
			filterField : true
		},{
			text : 'Paid Gross',
			minWidth : 100,
			align : 'right',
			reference : 'paidGrossEditable',
			renderer : Ext.util.Format.usMoney,
			dataIndex : 'paidGross',
			itemId : 'paidGrossCls',
			filterField : true,
			renderer : function(value, metaData, record) {
				if(record.get('isBatchDefault') != 1 && record.get('timecardType') != 'HRC'){
					return 'NA';
				}else{
					return Ext.util.Format.usMoney(value);
				}
			},
			editor : {
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				allowBlank : false,
				name : 'paidGross ',
				minValue : 0,
				maxValue : 999999999
			},
			listeners : {
				onChange : 'onPaidGrossChange'
			}
		}, {
			text : 'Total Gross',
			minWidth : 150,
			align : 'right',
			dataIndex : 'totalGross',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			filterField : true
		}, {
			text : 'Status',
			minWidth : 150,
			dataIndex : 'timecardStatus',
			reference: 'statusColumn',
			filterField : true,
			hidden : true
		}, {
			text : 'Estimated Gross',
			minWidth : 150,
			align : 'right',
			dataIndex : 'estimatedGross',
			reference : 'estimatedGrossColumn',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			filterField : true
		}, {
			text : 'Timecard Type',
			minWidth : 120,
			hidden : true,
			dataIndex : 'timecardType',
			filterField : true
		}, {
            text : 'Errors (E)',
            minWidth : 100,
            dataIndex : 'errorsCount',
            filterField : true
        }, {
            text : 'Warnings (W)',
            minWidth : 100,
            dataIndex : 'warningsCount',
            filterField : true
        }, {
			text : 'Notes',
			minWidth : 120,
			flex : 1,
			reference : 'notesColumn',
			dataIndex : 'notes',
			filterField : true
		}, {
			text : 'Check Memo',
			minWidth : 100,
			hidden : true,
			dataIndex : 'checkMemo',
			filterField : true
		}, {
			text : 'Prev Timecard Type',
			minWidth : 150,
			hidden : true,
			dataIndex : 'previousTimecardType',
			filterField : true
		}, {
			text : 'Adjusted From',
			minWidth : 120,
			// hidden : true,
			reference : 'batchAdjustedFromColumn',
			dataIndex : 'batchAdjustedFrom',
			filterField : true
		}, {
			text : 'Adjusted To',
			minWidth : 120,
			// hidden : true,
			reference : 'batchAdjustedToColumn',
			dataIndex : 'batchAdjustedTo',
			filterField : true
		}, {
			text : 'Adjustment',
			minWidth : 100,
			hidden : true,
			dataIndex : 'adjustmentType',
			filterField : true
		}, {
			text : 'Void Type',
			minWidth : 120,
			hidden : true,
			dataIndex : 'voidType'
		}, {
			text : 'DoNot ReCalculate Employer Taxes',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isDoNotReCalculateEmployerTaxes'
		}, {
			text : 'DoNot ReCalculate Employee Taxes',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isDoNotReCalculateEmployeeTaxes'
		}, {
			text : 'DoNot ReCalculate Workers Comp',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isDoNotReCalculateWorkersComp'
		}, {
			text : 'DoNot ReCalculate Handling Fees',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isDoNotReCalculateHandlingFees'
		}, {
			text : 'Reduce FWT',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isReduceFWT'
		}, {
			text : 'Reduce SWT',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isReduceSWT'
		}, {
			text : 'Resident Address',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isResidentAddress',
			filterField : true
		}, {
			text : 'Fed/State W4s',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isFederalStateW4s'
		}, {
			text : 'Force MTF Refund',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isForceMTFRefund'
		}, {
			text : 'Refund Original HF',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isRefundOriginalHF'
		}, {
			text : 'Force Garn Refund',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isForceGarnRefund'
		}, {
			text : 'Adjustment Reason',
			minWidth : 200,
			hidden : true,
			dataIndex : 'adjustmentReason',
			filterField : true
		}, {
			text : 'Errored',
			minWidth : 200,
			align : 'center',
			hidden : true,
			dataIndex : 'isErrored'
		}, {
			text : 'Payroll Source',
			minWidth : 200,
			hidden : true,
			dataIndex : 'timecardPayrollSource'
		}, {
			text : 'Timecard Warnings',
			minWidth : 200,
			hidden : true,
			dataIndex : 'isTimecardWarnings'
		}],
		bind : {
			store : '{timecardList}'
		},
		flex : 4,
		listeners : {
			itemdblclick : 'openTimeCardDetail'
		}
	}, {
		xtype : 'form',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		maxHeight : 105,
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'top',
			reference : 'bottomToolbar',
			// enableOverflow : true,
			defaults : {
				xtype : 'button'
			},
			items : [{
				text : 'Save',
				handler : 'onSaveBtnClick',
				iconCls : 'save-icon',
				reference : 'tbSaveBtn'
			},
			/*
			 * { xtype : 'tbseparator', reference : 'tbSaveBtnSep' },
			 */
			{
				text : 'Clear',
				handler : 'onClearBtnClick',
				reference : 'tbClearBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbClearBtnSep' },
			 */

			{
				text : 'Employee',
				handler : 'onEmployeeBtnClick',
				reference : 'tbEmployeeBtn'
			},
			/*
			 * { xtype : 'tbseparator', reference : 'tbEmployeeBtnSep' },
			 */
			{
				text : 'Eor-Emp',
				handler : 'onEorEmployeeBtnClick',
				reference : 'tbEorEmployeeBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbEorEmployeeBtnSep' },
			 */

			{
				text : 'Match',
				handler : 'onMatchBtnClick',
				reference : 'tbMatchBtn'
			},
			/*
			 * { xtype : 'tbseparator', reference : 'tbMatchBtnSep' },
			 */

			{
				text : 'Compute Batch',
				handler : 'onComputeBatchBtnClick',
				iconCls : 'compute-icon',
				reference : 'tbComputeBatchBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbComputeBatchBtnSep' },
			 */

			{
				text : 'Compute ALL',
				handler : 'onComputeAllBtnClick',
				iconCls : 'compute-icon',
				reference : 'tbComputeAllBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbComputeAllBtnSep' },
			 */

			{
				text : 'Reject Batch',
				hidden : true,
				handler : 'onRejectBatchBtnClick',
				reference : 'tbRejectBatchBtn'
			},

			/*
			 * { xtype : 'tbseparator', hidden : true, reference : 'tbRejectBatchBtnSep' }, { text : 'Calc Billing', hidden : true, handler : 'onCalcBillingBtnClick', reference : 'tbCalcBillingBtn' }, { xtype : 'tbseparator', hidden : true, reference : 'tbCalcBillingSep' },
			 */

			{
				text : 'TC Rpt',
				handler : 'onTCReportBtnClick',
				iconCls : 'table-icon',
				reference : 'tbTCReportBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbTCReportBtnSep' },
			 */

			{
				text : 'Audit Rpt',
				handler : 'onAuditReportBtnClick',
				reference : 'tbAuditReportBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbAuditReportBtnSep' },
			 */

			{
				text : 'PointZero',
				handler : 'onPointZeroBtnClick',
				iconCls : 'pt-zero-icon',
				reference : 'tbPointZeroBtn'
			},
			{
				xtype : 'button',
				text : 'Hot Budget',
				reference : 'btnHotBudget',
				handler : 'onHotBudgettBtnClick'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbPointZeroBtnSep' },
			 */

			{
				text : 'Pre-Invoice',
				hidden : true,
				handler : 'onPreInvoiceBtnClick',
				reference : 'tbPreInvoiceBtn'
			},

			/*
			 * { xtype : 'tbseparator', hidden : true, reference : 'tbPreInvoiceBtnSep' },
			 */

			{
				text : 'Display Reports',
				hidden : true,
				handler : 'onDisplayReportBtnClick',
				reference : 'tbDisplayReportBtn'
			},

			/*
			 * { xtype : 'tbseparator', hidden : true, reference : 'tbDisplayReportBtnSep' },
			 */

			{
				text : 'Approve Batch',
				handler : 'onApproveBatchBtnClick',
				iconCls : 'x-fa fa-check-circle color-green small-btn-font-size',
				hidden : true,
				reference : 'tbApproveBatchBtn'
			},

			/*
			 * { xtype : 'tbseparator', reference : 'tbApproveBatchBtnSep' },
			 */

			{
				text : 'ReOpen Batch',
				hidden : true,
				handler : 'onReOpenBatchBtnClick',
				reference : 'tbReOpenBatchBtn'
			},

			/*
			 * { xtype : 'tbseparator', hidden : true, reference : 'tbReOpenBatchBtnSep' },
			 */

			{
				text : 'Batch is Complete',
				hidden : true,
				itemId : 'tbBatchCompleteBtnItemId',
				handler : 'onBatchCompleteBtnClick',
				reference : 'tbBatchCompleteBtn'
			},

			/*
			 * { xtype : 'tbseparator', hidden : true, reference : 'tbBatchCompleteBtnSep' },
			 */

			{
				text : 'Submit Batch to CAPS',
				hidden : true,
				handler : 'onReceivedByCapsBtnClick',
				itemId : 'tbReceivedByCapsBtnItemId',
				reference : 'tbReceivedByCapsBtn'
			},

			/*
			 * { xtype : 'tbseparator', hidden : true, reference : 'tbReceivedByCapsBtnSep' },
			 */

			{
				text : 'Review Batch',
				hidden : true,
				handler : 'onReviewBatchBtnClick',
				reference : 'reviewBatchBtn'
			}, {
				text : 'Batch Entry Audit',
				handler : 'onBatchEntryAuditBtnClick',
				reference : 'batchEntryAuditBtn'
			}, {
				text : 'Timesheet Report',
				handler : 'onTimeSheetReportBtnClick',
				reference : 'onTimeSheetReportBtn'
			},{
				text : 'Notes Report',
				handler : 'onNotesReportBtnClick',
				reference : 'onNotesReportBtn'
			},{
				text : 'TC Review Log',
				handler : 'onAutomationTimecardReport',
				reference : 'onTCReviewLogBtn',
				itemId : 'tcReviewLogBtn',
				hidden : true
			},{
				text : 'Approve/Pre-Invoice Batch',
				handler : 'onApproveOrPreInvoiceBatchClick',
				iconCls : 'x-fa fa-check-circle color-green small-btn-font-size',
				hidden : true,
				reference : 'tbApproveOrPreInvoiceBatchBtn'
			}, {
				xtype : 'button',
				text : 'Un-Consolidate',
				reference : 'btnUnConsolidate',
				hidden : true,
				handler : 'onUnConsolidateBtnClick'
			}, {
				xtype : 'button',
				text : 'Upload Select TCRs',
				reference : 'btnUploadSelectTcr',
				hidden : true,
				handler : 'onUploadSelectTcrBtnClick'
			},	{
				xtype : 'button',
				text : 'Upload Notes Report',
				reference : 'btnUploadNotesReport',
				hidden : true,
				handler : 'onUploadNotesReportBtnClick'
			}]
		}],

		items : [{
			xtype : 'batch-timecardform',
			reference : 'timecardForm'
		}]
	}

	/*
	 * { xtype : 'batch-timecardform', region : 'south', url : '', flex : 1, split : true, collapsible : true, hideCollapseTool : true, header : false, maxHeight : 105, reference : 'timecardForm' }
	 */
	],
	listeners : {
		afterrender : 'afterTimecardsWindowRender',
		activate : 'computeOnFocus',
		close : 'closeTimecardWindow'
	}
});