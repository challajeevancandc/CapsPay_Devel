/**
 * project - ProjectAccrued model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectAccrued', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'payTypeCode',
				type : 'string'
			},
			{
				name : 'firstName',
				type : 'string'
			},
			{
				name : 'lastName',
				type : 'string'
			},
			{
				name : 'ssn',
				type : 'string'
			},
			{
				name : 'fringeType',
				type : 'string'
			},
			{
				name : 'batchnumber',
				type : 'string'
			},
			{
				name : 'fromDate',
				type : 'string'
			},
			{
				name : 'toDate',
				type : 'string'
			},
			{
				name : 'amount',
				type : 'float'
			},
			{
				name : 'paidHnw',
				type : 'float'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'employeeName',
				type : 'string'
			}]

});