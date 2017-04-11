/**
 * Main->Eor-PositivePay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.PositivePayAutomation', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'invoiceIds',
		type : 'string'
	}, {
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'employeeBankAccountNumber',
		type : 'string'
	}, {
		name : 'employeeBankRouteNumber',
		type : 'string'
	}, {
		name : 'paymentTypeIndication',
		type : 'string'
	}, /*{
		name : 'checkDate',
		type : 'date'
	},*/ {
		name : 'employeeName',
		type : 'string'
	}, {
		name : 'empName',
		type : 'string'
	}, {
		name : 'amCustomerNumber',
		type : 'string'
	}, {
		name : 'checkNumber',
		type : 'string'
	}, {
		name : 'checkAmount',
		type : 'string'
	}, {
		name : 'psPaymentId',
		type: 'int'
	}]
});