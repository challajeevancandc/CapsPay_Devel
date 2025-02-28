/**
 * Main->Eor-BatchCoverSheet model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.BatchCoverSheet', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'batchId',
		type : 'int'
	}, {
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'amCustomerNum',
		type : 'string'
	}, {
		name : 'clientCoordinatorName',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'jobNumber',
		type : 'string'
	}, {
		name : 'officeName',
		type : 'string'
	}, {
		name : 'contractType',
		type : 'string'
	}, {
		name : 'projectType',
		type : 'string'
	}, {
		name : 'city',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'wcType',
		type : 'string'
	}, {
		name : 'creditTerms',
		type : 'string'
	}, {
		name : 'createdUser',
		type : 'string'
	}, {
		name : 'arrivalDate',
		type : 'string'
	}, {
		name : 'dueDate',
		type : 'string'
	}, {
		name : 'runner',
		type : 'string'
	}, {
		name : 'payrollSource',
		type : 'string'
	}, {
		name : 'masterfiledUpdatedUser',
		type : 'string'
	}, {
		name : 'numberOfCorp',
		type : 'string'
	}, {
		name : 'keyedUpdatedUser',
		type : 'string'
	}, {
		name : 'numberOfTimecards',
		type : 'string'
	}, {
		name : 'qcqaUpdatedUser',
		type : 'string'
	}, {
		name : 'duplicateCheck',
		type : 'string'
	}, {
		name : 'clientContacts',
		type : 'string'
	}, {
		name : 'psuInfo',
		type : 'string'
	}, {
		name : 'checkDelivery',
		type : 'string'
	}, {
		name : 'invoiceDelivery',
		type : 'string'
	}, {
		name : 'isNonUnionOnly',
		type : 'string'
	}, {
		name : 'isUploadFiles',
		type : 'string'
	}, {
		name : 'isLineNumbers',
		type : 'string'
	}, {
		name : 'usesSoftware',
		type : 'string'
	}, {
		name : 'signatoryTo',
		type : 'string'
	}, {
		name : 'uploadFileType',
		type : 'string'
	}, {
		name : 'clientSetupNotes',
		type : 'string'
	}, {
		name : 'isAcceptsNonUnionGuarantees',
		type : 'string'
	}, {
		name : 'questionsSentTo',
		type : 'string'
	}, {
		name : 'auditIsSentTo',
		type : 'string'
	}, {
		name : 'findApprovalIsFrom',
		type : 'string'
	}, {
		name : 'invoiceIsSentTo',
		type : 'string'
	}, {
		name : 'clerks',
		type : 'string'
	}, {
		name : 'coordinators',
		type : 'string'
	}, {
		name : 'duplicateCheckingForAll',
		type : 'string'
	}, {
		name : 'notesProcessing',
		type : 'string'
	}, {
		name : 'isQuestionsSent',
		type : 'int'
	}, {
		name : 'auditSentUpdatedOn',
		type : 'string'
	}, {
		name : 'invoiceSent',
		type : 'string'
	}, {
		name : 'coverSheetNotes',
		type : 'string'
	}, {
		name : 'invoiceCopies',
		type : 'string'
	}, {
		name : 'officeAbbreviation',
		type : 'string'
	}, {
		name : 'isMailChecks',
		type : 'string'
	}, {
		name : 'isChecksReturnToCoordinator',
		type : 'string'
	}, {
		name : 'isCheckCopies',
		type : 'string'
	}, {
		name : 'isMailChecksExceptForTheseNames',
		type : 'string'
	}, {
		name : 'isInvoiceOnly',
		type : 'string'
	}, {
		name : 'userId',
		type : 'string'
	},
	{
		name : 'timecardsVia',
		type : 'string'
	},{
		name : 'onboardingVia',
		type : 'string'
	}]
});