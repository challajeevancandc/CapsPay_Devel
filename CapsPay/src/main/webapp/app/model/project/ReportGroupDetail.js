/**
 * Project - Report Group Detail Model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ReportGroupDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'reportGroupDetailId',
	fields : [
			{
				name : 'reportGroupDetailId'
			},
			{
				name : 'reportName'
			},
			{
				name : 'isBreakOnCostCode'
			},
			{
				name : 'reportOrder'
			},
			{
				name : 'batchCopies'
			},
			{
				name : 'editCopies'
			},
			{
				name : 'invoiceCopies'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			}]
});