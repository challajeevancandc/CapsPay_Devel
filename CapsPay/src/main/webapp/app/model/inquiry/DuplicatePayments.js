/**
 * inquiry - DuplicatePayments model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.DuplicatePayments', {
	extend : 'Ext.data.Model',
	//idProperty : 'timecardHeaderId',
	fields : [
			{
				name : 'timecardHeaderId',
				type : 'int'
			},
			{
				name : 'lastName',
				type : 'string'
			},
			{
				name : 'firstName',
				type : 'string'
			},
			{
				name : 'ssn',
				type : 'string'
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
				name : 'performanceType',
				type : 'string'
			},
			{
				name : 'paymentType',
				type : 'string'
			},
			{
				name : 'costCode',
				type : 'string'
			},
			{
				name : 'clientProjectJobNumber',
				type : 'string'
			},
			{
				name : 'payUnits',
				type : 'float'
			},
			{
				name : 'payRate',
				type : 'float'
			},
			{
				name : 'payAmount',
				type : 'float'
			},
			{
				name : 'isAdjustment',
				type : 'int'
			},
			{
				name : 'isCheckNumbersAssigned',
				type : 'int'
			}]

});