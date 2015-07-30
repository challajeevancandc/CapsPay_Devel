/**
 * inquiry - DuplicatePayments model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.DuplicatePayments', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'lastName'
			},
			{
				name : 'firstName'
			},
			{
				name : 'ssn'
			},
			{
				name : 'projectName'
			},
			{
				name : 'batch'
			},
			{
				name : 'workStartDate'
			},
			{
				name : 'occCode'
			},
			
			{
				name : 'paymentType'
			},
			{
				name : 'costCode'
			},
			{
				name : 'cpjn'
			},
			{
				name : 'payUnits'
			},
			{
				name : 'payRate'
			},
			{
				name : 'payAmount'
			},
			{
				name : 'isAdjustment'
			},
			{
				name : 'isCheckNumbersAssigned'
			},
			{
				name : 'batchStatus'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}]

});