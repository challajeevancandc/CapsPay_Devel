/**
 * Main->A/R ACH Debits model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.ARACHDebits', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'invoiceId',
		type : 'int'
	}, {
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'invoiceNumber',
		type : 'string'
	}, {
		name : 'amCustomerNumber',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'creditTerms',
		type : 'string'
	}, {
		name : 'payDate',
		type : 'string'
	}, {
		name : 'paymentDueOn',
		type : 'string'
	}, {
		name : 'invoiceTotal',
		type : 'float'
	}, {
		name : 'invoiceBalance',
		type : 'float'
	}, {
		name : 'bankRoute',
		type : 'string'
	}, {
		name : 'bankAccount',
		type : 'string'
	}, {
		name : 'comments',
		type : 'string'
	}, {
		name : 'corpCode',
		type : 'string'
	}, {
		name : 'isSelected',
		type : 'int'
	}, {
		name : 'isPaymentOnHold',
		type : 'int'
	}, {
		name : 'accountType',
		type : 'string'
	}, {
		name : 'bankName',
		type : 'string'
	}, {
		name : 'sequence',
		type : 'int'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'clientBankingInformationId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'isACHDebitConsolidateToOneTransaction',
		type : 'int'
	}, {
		name : 'isACHDebitSpecialRequirements',
		type : 'int'
	}, {
		name : 'achDebitNotes ',
		type : 'string'
	}]
});