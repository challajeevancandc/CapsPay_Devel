	/**
 * Main's project - Batches view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.Batches', {
	extend : 'Ext.container.Container',
	xtype : 'project-batches',
	title : 'Locations',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.project.batches.BatchesModel', 'CapsPay.view.mainview.project.batches.BatchesController', 'CapsPay.view.mainview.project.batches.BatchesForm'],
	controller : 'project-batches-viewctrl',
	viewModel : {
		type : 'project-batches-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'batchesGrid',
	formReference : 'batchesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
        itemId : 'batchGridItemId',
		enableGridFilter : true,
		viewConfig : {
			// based upon adjustment change the row
			// color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isAdjustment') == 1) {
					if (record.get('checksPrinted') == 1) {
						return 'bw-grid-adjustment-cp';
					} else {
						return 'bw-grid-adjustment';
					}
				} else {
					if (record.get('checksPrinted') == 1) {
						return 'bw-grid-cp';
					} else {
						return 'bw-grid-open';
					}
				}
			}
		},
		region : 'center',
		reference : 'batchesGrid',
		modelName : 'CapsPay.model.project.Batches',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			cls : 'tbLblCls',
			fieldLabel : 'Status',
			labelWidth : 80,
			emptyText : 'Select Status...',
			reference : 'searchBatchStatusCmb',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			labelSeparator : '',
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{batchStatusList}'
			},
			name : 'status',
			listeners : {
				select : 'onBatchStatusSelect',
				itemdblclick : 'openTimeCardList'
			}
		}, {
			xtype : 'checkbox',
			cls : 'tbLblCls',
			fieldLabel : 'Show Batches from all projects',
			labelWidth : 190,
			labelSeparator : '',
			margin : '0 0 0 10',
			inputValue : 1,
			uncheckedValue : 0,
			reference : 'showBatchesCb',
			name : 'showBatches',
			listeners : {
				change : 'showAllProjectBatchClick'
			}
		}, {
			xtype : 'displayfield',
			fieldCls : 'displayfield-batch',
			fieldLabel : '',
			labelWidth : 190,
			labelSeparator : '',
			margin : '0 0 0 40',
			hidden : true,
			value : 'Client Has Outstanding Balance, Please Contact Supervisor.',
			reference : 'showHasOutstandingMsg'
		}],

		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Pay Date',
			dataIndex : 'payDate',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Batch Num',
			dataIndex : 'batchId',// idbatch
			minWidth : 100,
			filterField : true
		// flex : 1,
		}, {
			text : 'Batch Type',
			dataIndex : 'batchType',
			reference : 'batchTypeColumn',
			filterField : true,
			minWidth : 100
		}, {
			text : 'Batch Description',
			dataIndex : 'batchDescription',
			minWidth : 200,
			filterField : true
		},{
			text : 'Payroll Source',
			dataIndex : 'payrollSource',
			reference : 'payrollSourceColumn',
			minWidth : 100,
			filterField : true
		}, {
			text : 'Batch Status',
			dataIndex : 'batchStatus',
			minWidth : 100,
			renderer : function(value) {
				return Helper.showStatus(value);
			},
			filterField : true
		}, {
			text : 'Work Start Date',
			dataIndex : 'workStartDate',
			minWidth : 130,
			filterField : true
		}, {
			text : 'Timecards',
			dataIndex : 'numCards',
			minWidth : 100,
			filterField : true
		}, {
			text : 'Notes',
			dataIndex : 'notes',
			reference : 'notesColumn',
			minWidth : 40,
			filterField : true
		}, {
			text : 'Due Date',
			dataIndex : 'dueDate',
			reference : 'dueDateColumn',
			minWidth : 80,
			filterField : true
		}, {
			text : 'Office',
			dataIndex : 'officeAbbreviation',
			minWidth : 70,
			filterField : true
		}, {
			text : 'Location Id',
			dataIndex : 'locationId',
			minWidth : 70,
			hidden : true
		}, {
			text : 'ProjectLocation Id',
			dataIndex : 'projectLocationId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Office Id',
			dataIndex : 'officeId',
			minWidth : 50,
			hidden : true
		}, {
			text : 'OfficeInvoice Id',
			dataIndex : 'officeInvoiceId',
			minWidth : 80,
			hidden : true
		},  {
			text : 'Waive Mp',
			dataIndex : 'isWaiveMp',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Use French Hours',
			dataIndex : 'isUseFrenchHours',
			minWidth : 100,
			hidden : true
		}, {
			text : 'French Hours Day 1',
			dataIndex : 'frenchHoursDay1',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 2',
			dataIndex : 'frenchHoursDay2',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 3',
			dataIndex : 'frenchHoursDay3',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 4',
			dataIndex : 'frenchHoursDay4',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 5',
			dataIndex : 'frenchHoursDay5',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 6',
			dataIndex : 'frenchHoursDay6',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 7',
			dataIndex : 'frenchHoursDay7',
			minWidth : 130,
			hidden : true
		}, {
			text : 'Pay Premium Ot',
			dataIndex : 'isAllowPremiumOT',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Ignore Premium Ot',
			dataIndex : 'isIgnorePremiumOT',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Allow Walking Meals',
			dataIndex : 'isAllowWalkingMeals',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Project Special Rule',
			dataIndex : 'projectSpecialRule',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Travel at OT PremRate',
			dataIndex : 'isTravelAtOTPremRate',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Ignore Producers Week',
			dataIndex : 'isIgnoreProducersWeek',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Project',
			dataIndex : 'projectName',
			reference : 'projectNameColumn',
			minWidth : 60,
			hidden : true,
			filterField : true
		}, {
			text : 'Project Id',
			dataIndex : 'projectId',
			minWidth : 60,
			hidden : true
		}, {
			text : 'Default Work Zone',
			dataIndex : 'defaultWorkZone',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Suppress Reg Pay',
			dataIndex : 'isSuppressRegPay',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Check Memo',
			dataIndex : 'checkMemo',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Client/Production Job Number',
			dataIndex : 'clientProductionJobNumberId',
			minWidth : 150,
			hidden : true
		}, {
			text : 'Signatory Number',
			dataIndex : 'signatoryNumber',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Signatory Account',
			dataIndex : 'signatoryAccount',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Created Date',
			dataIndex : 'createDatetime',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Check Numbers Assigned',
			dataIndex : 'checkNumbersAssigned',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Checks Printed',
			dataIndex : 'checksPrinted',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Sent To Accounting',
			dataIndex : 'sentToAccounting',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Adjustment',
			dataIndex : 'isAdjustment',
			minWidth : 80,
			hidden : true
		}, {
			text : 'InternalUse',
			dataIndex : 'isInternalUse',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Check Pay Period Override',
			dataIndex : 'checkPayPeriodOverride',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Last Updated By',
			dataIndex : 'updateUser',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Last Updated Date',
			dataIndex : 'updateDatetime',
			minWidth : 100,
			hidden : true
		}, {
			text : 'isCfwtExempt',
			dataIndex : 'isCfwtExempt',
			minWidth : 100,
			hidden : true
		}, {
			text : 'isDoNotDisplayChecks',
			dataIndex : 'isDoNotDisplayChecks',
			minWidth : 100,
			hidden : true
		}, {
			text : 'eCAD',
			dataIndex : 'eCAD',
			minWidth : 100,
			hidden : true
		}, {
			text : 'liveChecksOnly',
			dataIndex : 'liveChecksOnly',
			minWidth : 100,
			hidden : true
		}, {
			text : 'payrollInputId',
			dataIndex : 'payrollInputId',
			minWidth : 30,
			hidden : true
		},{
			text : 'Timecard Review',
			dataIndex : 'isTimecardReview',
			minWidth : 30,
			hidden : true,
			hideable: false
		},{
			text : 'Enable TC Review Log',
			dataIndex : 'enableTCReviewLog',
			minWidth : 30,
			hidden : true,
			hideable: false
		},{
			text : 'Enable Upload',
			dataIndex : 'enableUploadButton',
			minWidth : 30,
			hidden : true,
			hideable: false
		},{
			text : '',
			dataIndex : '',
			minWidth : 70
		},{
			text : 'Check per Timecard',
			dataIndex : 'isPaySheetPerTimecard',
			minWidth : 30,
			hidden : true
		}],
		bind : {
			store : '{batchesList}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemdblclick : 'openTimeCardDetail'
		}
	}, {
		xtype : 'project-batchesform',
		url : 'batchController/saveOrUpdateBatch',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'PaBatch',
		reference : 'batchesForm'
	}],
	listeners : {
		afterrender : 'onBatchViewRender'
	}
});