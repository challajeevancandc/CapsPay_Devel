/**
 * Main->Eor-Consolidate model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Consolidate', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'officeName'
			},
			{
				name : 'clientName'
			},
			{
				name : 'idClient'
			},
			{
				name : 'projectName'
			},
			{
				name : 'idProject'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'batchType'
			},
			{
				name : 'batchDescription'
			},
			{
				name : 'batchStatus'
			},
			{
				name : 'clientParent'
			},
			{
				name : 'billingPool'
			},
			{
				name : 'workStartDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.workStartDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'noOfTimecards'
			},
			{
				name : 'note'
			},
			{
				name : 'idOffice'
			},
			{
				name : 'idOfficeInvoice'
			},
			{
				name : 'wageBasePerClient'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});