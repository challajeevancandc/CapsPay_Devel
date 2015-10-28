/**
 * project - ProjectAccrued model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectAccrued', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'payTypeCode'
			},
			{
				name : 'firstName'
			},
			{
				name : 'lastName'
			},
			{
				name : 'ssn'
			},
			{
				name : 'fringeType'
			},
			{
				name : 'batchnumber'
			},
			{
				name : 'fromDate'
			},
			{
				name : 'toDate'
			},
			{
				name : 'amount'
			},
			{
				name : 'paidHnw'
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
			},
			{
				name : 'employeeName',
				type : 'string',
				convert : function(v, record) {
					return record.get('firstName') + ', '
							+ record.get('lastName')
				}
			}]

});