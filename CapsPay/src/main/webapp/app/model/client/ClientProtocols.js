/**
 * Client Rebates model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientProtocols', {
	extend : 'Ext.data.Model',
	idProperty : 'clientProtocolId',
	fields : [{
		name : 'clientProtocolId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'clientContacts',
		type : 'string'
	}, {
		name : 'checkDelivery',
		type : 'string'
	}, {
		name : 'otherCheckDelivery',
		type : 'string'
	}, {
		name : 'invoiceDelivery',
		type : 'string'
	}, {
		name : 'otherInvoiceDelivery',
		type : 'string'
	}, {
		name : 'isNonUnionOnly',
		type : 'string'
	}, {
		name : 'signatoryTo',
		type : 'string'
	}, {
		name : 'isUploadFiles',
		type : 'string'
	}, {
		name : 'uploadFileType',
		type : 'string'
	}, {
		name : 'isLineNumbers',
		type : 'string'
	}, {
		name : 'isUsesInterface',
		type : 'string'
	}, {
		name : 'interfaceFormat',
		type : 'string'
	}, {
		name : 'usesSoftware',
		type : 'string'
	}, {
		name : 'etcUsedFor',
		type : 'string'
	}, {
		name : 'isSetWorkWeek',
		type : 'string'
	}, {
		name : 'workWeek',
		type : 'string'
	}, {
		name : 'egnyteFolderName',
		type : 'string'
	}, {
		name : 'clientTerms',
		type : 'string'
	}, {
		name : 'isAcceptsNonUnionGuarantees',
		type : 'string'
	}, {
		name : 'isRoundToThePenny',
		type : 'string'
	}, {
		name : 'regularPayrollReleaseDate',
		type : 'string'
	}, {
		name : 'additionalProcessingProtocol',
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
		name : 'invoiceProtocol',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'clientSetupNotes',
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
		name : 'frFirstFollowUpHours',
		type : 'int'
	}, {
		name : 'frFollowUpHours',
		type : 'int'
	},{
		name : 'clientServicesNotes',
		type : 'string'
	}]
});