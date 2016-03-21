/**
 * inquiry - Employee model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.Employee', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeId',
	fields : [
			{
				name : 'eorEmployeeId',
				type : 'int'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'workStartDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.workStartDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'workEndDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.workEndDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'locationCode',
				type : 'string'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'payCode',
				type : 'string'
			},
			{
				name : 'payUnits',
				type : 'float'
			},
			{
				name : 'payAmount',
				type : 'float'
			},
			{
				name : 'paidAmount',
				type : 'float'
			},
			{
				name : 'hourlyScaleRate',
				type : 'float'
			},
			{
				name : 'payRate',
				type : 'float'
			},
			{
				name : 'unionId',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'agentNumber',
				type : 'string'
			},
			{
				name : 'invoiceNumber',
				type : 'int'
			},
			{
				name : 'checkNumber',
				type : 'int'
			},
			{
				name : 'checkDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.checkDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'revMaskCorp',
				type : 'string'
			},
			{
				name : 'expMaskCorp',
				type : 'string'
			},
			{
				name : 'customerNumber',
				type : 'string'
			},
			{
				name : 'voucherNumber',
				type : 'string'
			},
			{
				name : 'pensionHours',
				type : 'float'
			},
			{
				name : 'paymentStatus',
				type : 'string'
			}]

});