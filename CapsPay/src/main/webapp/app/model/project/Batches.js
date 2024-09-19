/**
 * project - Batches model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.Batches', {
	extend : 'Ext.data.Model',
	idProperty : 'batchId',
	fields : [{
		name : 'batchId',// idbatch //BatchNum
		type : 'int'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'officeId',
		type : 'int'
	}, {
		name : 'officeInvoiceId',
		type : 'int'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'invoiceId',
		type : 'int'
	},
	/*
	 * { name : 'invoiceGroupId' , type : 'int' },
	 */
	{
		name : 'signatoryNumber',
		type : 'string'
	}, {
		name : 'signatoryAccount',
		type : 'string'
	},

	{
		name : 'batchType',
		type : 'string'
	}, {
		name : 'batchDescription',
		type : 'string'
	}, {
		name : 'batchStatus',
		type : 'string'
	}, {
		name : 'preConsoleStatus',
		type : 'string'
	}, {
		name : 'payDate',
		type : 'string'
	}, {
		name : 'dueDate',
		type : 'string'
	}, {
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'workEndDate',
		type : 'string'
	}, {
		name : 'isUseFrenchHours',
		type : 'int'
	}, {
		name : 'isAllowWalkingMeals',
		type : 'int'
	}, {
		name : 'isWaiveMp',
		type : 'int'
	}, {
		name : 'isIgnorePremiumOT',
		type : 'int'
	}, {
		name : 'isAllowPremiumOT',
		type : 'int'
	}, {
		name : 'isTravelAtOTPremRate',
		type : 'int'
	}, {
		name : 'isIgnoreProducersWeek',
		type : 'int'
	}, {
		name : 'amTransactionNumber',
		type : 'string'
	}, {
		name : 'frenchHoursDay1',
		type : 'string'
	}, {
		name : 'frenchHoursDay2',
		type : 'string'
	}, {
		name : 'frenchHoursDay3',
		type : 'string'
	}, {
		name : 'frenchHoursDay4',
		type : 'string'
	}, {
		name : 'frenchHoursDay5',
		type : 'string'
	}, {
		name : 'frenchHoursDay6',
		type : 'string'
	}, {
		name : 'frenchHoursDay7',
		type : 'string'
	}, {
		name : 'projectSpecialRuleId',
		type : 'int'
	}, {
		name : 'projectSpecialRule',
		type : 'string'
	}, {
		name : 'isSuppressRegPay',
		type : 'int'
	}, {
		name : 'defaultWorkZone',
		type : 'string'
	}, {
		name : 'isDefaultOnProd',
		type : 'int'
	}, {
		name : 'processStatus',
		type : 'string'
	}, {
		name : 'checkMemo',
		type : 'string'
	}, {
		name : 'checkPayPeriodOverride',
		type : 'string'
	}, {
		name : 'isInternalUse',
		type : 'int'
	}, {
		name : 'isRxdFromClient',
		type : 'int'
	}, {
		name : 'isEtcBatch',
		type : 'int'
	}, {
		name : 'isReviewed',
		type : 'int'
	}, {
		name : 'isCfwtExempt',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'createdUser',
		type : 'int'
	},{
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), 'Y-m-d H:i:s');
		}
	}, {
		name : 'userId',
		type : 'string'
	},
	{
		name : 'createdBy',
		type : 'string'
	},

	{
		name : 'isCopyCommand',
		type : 'boolean'
	}, {
		name : 'officeAbbreviation', // Office
		type : 'string'
	}, {
		name : 'projectName', // Project
		type : 'string'
	}, {
		name : 'numCards', // Timecards
		type : 'int'
	}, {
		name : 'notes', // Notes
		type : 'string'
	}, {
		name : 'checkNumbersAssigned', // checkNumbersAssigned
		type : 'string'
	}, {
		name : 'checksPrinted', // Check Printed
		type : 'string'
	}, {
		name : 'sentToAccounting',// Sent to Accounting
		type : 'string'
	}, {
		name : 'isAdjustment', // isAdjustment
		type : 'int'
	}, {
		name : 'batchIdTo',
		type : 'int'
	}, {
		name : 'submittedDate',
		type : 'string'
	}, {
		name : 'arrivalDate',
		type : 'string'
	}, {
		name : 'payrollSourceId',
		type : 'int'
	}, {
		name : 'payrollSource',
		type : 'string'
	}, {
		name : 'isDoNotDisplayChecks',
		type : 'int'
	}, {
		name : 'eCAD',
		type : 'string'
	}, {
		name : 'liveChecksOnly',
		type : 'int'
	}, {
		name : 'arrivalTime',
		type : 'string'
	}, {
		name : 'isDueDateNull',
		type : 'int'
	}, {
		name : 'payrollInputId',
		type : 'int'
	}, {
		name : 'isTimecardReview',
		type : 'int'
	},{
		name : 'enableTCReviewLog',
		type : 'int'
	},{
		name : 'enableUploadButton',
		type:  'int'
	},{
		name : 'reportGroupId',
		type : 'int'
	},{
		name : 'hasPayPeriod',
		type : 'int'
	},{
		name : 'projectHasPayPeriod',
		type : 'int'
	},{
		name : 'clientHasPayPeriod',
		type : 'int'
	}]
});