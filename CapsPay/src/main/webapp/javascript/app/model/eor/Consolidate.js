/**
 * Main->Eor-Consolidate model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Consolidate', {
	extend : 'Ext.data.Model',
	idProperty : 'consolidateId',
	fields : [
			{
				name : 'consolidateId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'officeName',
				type : 'string'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'batchType',
				type : 'string'
			},
			{
				name : 'batchDescription',
				type : 'string'
			},
			{
				name : 'batchStatus',
				type : 'string'
			},
			{
				name : 'clientParent',
				type : 'string'
			},
			{
				name : 'billingPool',
				type : 'string'
			},
			{
				name : 'workStartDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.workStartDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'noOfTimecards',
				type : 'int'
			},
			{
				name : 'note',
				type : 'string'
			},
			{
				name : 'officeId',
				type : 'int'
			},
			{
				name : 'officeInvoiceId',
				type : 'int'
			},
			{
				name : 'wageBasePerClient',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'string'
			} ]
});